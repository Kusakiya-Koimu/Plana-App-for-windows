import 'dart:convert';
import 'dart:io';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:plana_app/core/store/app_stores.dart';
import 'package:plana_app/features/assistant/agent_model.dart';
import 'package:plana_app/features/assistant/custom_endpoint.dart';
import 'package:plana_app/features/assistant/assistant_settings.dart';
import 'package:plana_app/features/assistant/llm/http_provider.dart';
import 'package:plana_app/features/assistant/llm/llm_provider.dart';
import 'package:plana_app/features/workshop/idea_workspace_provider.dart';

class _Endpoints extends CustomEndpointsNotifier {
  _Endpoints(this.endpoints);
  final List<CustomEndpoint> endpoints;
  @override
  Future<List<CustomEndpoint>> build() async => endpoints;
}

class _Settings extends AssistantSettingsNotifier {
  @override
  Future<AssistantSettings> build() async =>
      const AssistantSettings(stream: true);
}

void main() {
  test(
    'separate planner and writer hit their selected HTTP endpoints',
    () async {
      final routes = <String>[];
      final payloads = <Map>[];
      final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
      server.listen((request) async {
        final data = jsonDecode(await utf8.decoder.bind(request).join());
        payloads.add(data);
        routes.add(
          '${request.uri.path}:${data['model']}:${data['stream'] ?? false}',
        );
        const message = {'role': 'assistant', 'content': '{"ok":true}'};
        const usage = {
          'prompt_tokens': 37,
          'completion_tokens': 11,
          'completion_tokens_details': {'reasoning_tokens': 6},
        };
        if (data['stream_options'] != null) {
          request.response.headers.contentType = ContentType(
            'text',
            'event-stream',
          );
          request.response.writeln(
            'data: ${jsonEncode({
              'choices': [
                {'delta': message, 'finish_reason': 'stop'},
              ],
            })}\n',
          );
          request.response.writeln(
            'data: ${jsonEncode({'choices': [], 'usage': usage})}\n',
          );
          request.response.writeln('data: [DONE]\n');
        } else {
          request.response.headers.contentType = ContentType.json;
          request.response.write(
            jsonEncode({
              'choices': [
                {'message': message},
              ],
              if (data['stream'] != true || data['model'] == 'model-writer')
                'usage': usage,
            }),
          );
        }
        await request.response.close();
      });
      addTearDown(() => server.close(force: true));
      final stores = AppStores.ephemeral();
      final endpoints = [
        for (final id in ['planner', 'writer'])
          CustomEndpoint(
            id: id,
            name: id,
            format: AgentApiFormat.openai,
            baseUrl: 'http://127.0.0.1:${server.port}/$id',
            apiKey: 'local-test',
            model: 'model-$id',
          ),
      ];
      final c = ProviderContainer(
        overrides: [
          appStoresProvider.overrideWithValue(stores),
          customEndpointsProvider.overrideWith(() => _Endpoints(endpoints)),
          assistantSettingsProvider.overrideWith(_Settings.new),
        ],
      );
      addTearDown(c.dispose);
      final w = c.read(ideaWorkspaceProvider);
      for (final (role, stream, limit) in [
        ('planner', false, 2500),
        ('planner', true, 2500),
        ('planner', true, null),
        ('writer', false, 2500),
      ]) {
        final frame = <String, dynamic>{
          'stage': role,
          'stream': stream,
          'maxOutputTokens': ?limit,
          'model': customModelKey(role, 'model-$role'),
          'instruction': 'return data',
          'input': {},
          'schema': {},
        };
        final result = await w.completeModel!(frame);
        expect(result, '{"ok":true}');
        final capped = role == 'planner' && limit != null;
        expect(payloads.last['max_tokens'], capped ? limit : null);
        expect(
          payloads.last['stream_options'],
          capped && stream ? {'include_usage': true} : null,
        );
        expect(
          frame['usage'],
          capped ? {'inputTokens': 37, 'outputTokens': 11} : null,
        );
      }
      expect(routes, [
        '/planner/chat/completions:model-planner:false',
        '/planner/chat/completions:model-planner:true',
        '/planner/chat/completions:model-planner:true',
        '/writer/chat/completions:model-writer:true',
      ]);
    },
  );

  test(
    'planner caps are sent in each wire format without replacing thinking config',
    () {
      Map body(
        EndpointRoute route, {
        String model = 'chat',
        int? cap = 3000,
        ThinkLevel think = ThinkLevel.high,
      }) {
        final provider = llmProviderFor(
          CustomEndpoint(
            id: 'test',
            name: 'test',
            format: route.format,
            wire: route,
            baseUrl: '',
            apiKey: 'test',
            model: model,
          ),
        );
        return provider.requestBody(
          LlmRequest(
            system: '',
            messages: const [],
            think: think,
            maxOutputTokens: cap,
          ),
          stream: true,
        );
      }

      expect(body(EndpointRoute.chat)['max_completion_tokens'], 3000);
      expect(
        body(
          EndpointRoute.chat,
          model: 'deepseek-flash',
          think: ThinkLevel.auto,
        )['thinking'],
        {'type': 'disabled'},
      );
      expect(
        body(
          EndpointRoute.chat,
          model: 'deepseek-flash',
          think: ThinkLevel.auto,
          cap: null,
        )['thinking'],
        isNull,
      );
      expect(
        body(EndpointRoute.chat, model: 'deepseek-flash')['reasoning_effort'],
        'high',
      );
      expect(body(EndpointRoute.responses)['max_output_tokens'], 3000);
      expect(body(EndpointRoute.ollama)['options'], {'num_predict': 3000});
      final claude = body(EndpointRoute.messages);
      expect(claude['max_tokens'], 3000);
      expect(claude['thinking']['budget_tokens'], 1500);
      expect(body(EndpointRoute.messages, cap: 1000)['thinking'], isNull);
      expect(
        body(EndpointRoute.messages, cap: null)['max_tokens'],
        4096 + 8192,
      );
      final gemini = body(
        EndpointRoute.gemini,
        model: 'gemini-3-pro',
      )['generationConfig'];
      expect(gemini['maxOutputTokens'], 3000);
      expect(gemini['thinkingConfig']['thinkingLevel'], 'HIGH');
      expect(
        body(
          EndpointRoute.gemini,
        )['generationConfig']['thinkingConfig']['thinkingBudget'],
        1500,
      );
      expect(
        body(
          EndpointRoute.gemini,
          cap: null,
        )['generationConfig']['thinkingConfig']['thinkingBudget'],
        16384,
      );
    },
  );

  test(
    'usage counts cumulative frames once and leaves missing counts unreported',
    () {
      final claude = LlmUsage()
        ..observe({
          'message': {
            'usage': {
              'input_tokens': 3,
              'cache_read_input_tokens': 10,
              'cache_creation_input_tokens': 7,
              'output_tokens': 1,
            },
          },
        })
        ..observe({
          'usage': {'output_tokens': 9},
        });
      final responses = LlmUsage()
        ..observe({
          'response': {
            'usage': {
              'input_tokens': 20,
              'output_tokens': 9,
              'output_tokens_details': {'reasoning_tokens': 3},
            },
          },
        });
      final gemini = LlmUsage()
        ..observe({
          'usageMetadata': {
            'promptTokenCount': 20,
            'candidatesTokenCount': 5,
            'thoughtsTokenCount': 4,
          },
        });
      final ollama = LlmUsage()
        ..observe({'prompt_eval_count': 20, 'eval_count': 9});
      for (final usage in [claude, responses, gemini, ollama]) {
        expect(usage.counts, {'inputTokens': 20, 'outputTokens': 9});
      }
      final incomplete = LlmUsage()
        ..observe({
          'usage': {'input_tokens': 6},
        });
      expect(incomplete.counts, isNull);
    },
  );
}
