import 'package:flutter/material.dart';

import '../assistant/widgets/reply_body.dart' show copyText;
import 'draw_setting_controls.dart';
import 'idea_workspace.dart';

Future<void> showWriterPreview(
  BuildContext context,
  IdeaWorkspace api,
  String id,
  String brief,
) {
  // Start when the dialog attaches its listener, including for immediate errors.
  late final preview = api.request(
    'constellation/preview-writer',
    body: {'id': id, 'brief': brief},
  );
  var raw = false;
  return showDialog<void>(
    context: context,
    builder: (context) => FutureBuilder(
      future: preview,
      builder: (context, snapshot) {
        final frame = snapshot.data as IdeaRow?;
        final input = frame?['input'] as IdeaRow?;
        final message = frame == null ? null : workshopUserMessage(frame);
        final theme = Theme.of(context);
        final colors = theme.colorScheme;
        Widget text(String value) => SelectableText(
          value,
          style: theme.textTheme.bodyMedium?.copyWith(height: 1.55),
        );

        return StatefulBuilder(
          builder: (context, update) => AlertDialog(
            backgroundColor: settingsBackground(theme),
            surfaceTintColor: Colors.transparent,
            insetPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 18,
            ),
            titlePadding: const EdgeInsets.fromLTRB(20, 14, 14, 0),
            title: Row(
              children: [
                const Expanded(child: Text('发给写词助手的内容')),
                if (message != null)
                  TextButton(
                    onPressed: () => update(() => raw = !raw),
                    child: Text(raw ? '分段查看' : '查看原文'),
                  ),
              ],
            ),
            contentPadding: const EdgeInsets.fromLTRB(20, 10, 20, 0),
            content: SizedBox(
              width: 680,
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (snapshot.error case final error?)
                      SelectableText(
                        error is StateError ? error.message : error.toString(),
                        style: TextStyle(color: colors.error),
                      )
                    else if (input == null || message == null)
                      const LinearProgressIndicator()
                    else ...[
                      if (frame!['reuse'] == true)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: Text(
                            '这次会沿用已写好的词，不会再次发送。',
                            style: TextStyle(color: colors.primary),
                          ),
                        ),
                      if (raw)
                        text(message)
                      else ...[
                        text(input['brief']),
                        for (final role in ideaRows(
                          input['characters'] ?? [],
                        )) ...[
                          const Divider(height: 24),
                          Text(
                            "OC 原词 · ${role['displayName']}",
                            style: theme.textTheme.titleSmall,
                          ),
                          const SizedBox(height: 4),
                          text(role['prompt']),
                        ],
                      ],
                    ],
                  ],
                ),
              ),
            ),
            actions: [
              if (message != null)
                TextButton.icon(
                  icon: const Icon(Icons.copy_outlined, size: 16),
                  onPressed: () => copyText(context, message),
                  label: const Text('复制原文'),
                ),
              FilledButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('关闭'),
              ),
            ],
          ),
        );
      },
    ),
  );
}
