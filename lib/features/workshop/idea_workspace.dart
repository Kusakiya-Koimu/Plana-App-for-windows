import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

typedef IdeaRow = Map<String, dynamic>;
List<IdeaRow> ideaRows(dynamic value) => (value as List).cast<IdeaRow>();

class IdeaWorkspace {
  IdeaWorkspace({
    File? worker,
    this.dataDirectory,
    this.completeModel,
    this.readOcEntries,
    this.readStyles,
    this.readModels,
    this.readWriterPreset,
    this.native,
  }) : worker = worker ?? installedWorker;

  static final _tools = Directory(
    '${File(Platform.resolvedExecutable).parent.path}/tools',
  );
  static File get installedWorker => File('${_tools.path}/idea/worker.py');
  final File worker;
  final Directory? dataDirectory;
  final Future<String?> Function(IdeaRow)? completeModel;
  final FutureOr<List<IdeaRow>> Function()? readOcEntries;
  final Future<List<IdeaRow>> Function()? readStyles, readModels;
  final Future<IdeaRow> Function()? readWriterPreset;
  final Future<IdeaRow> Function(IdeaRow)? native;
  String? importFrom;
  // A new manual tab must read the state after the previous tab's last edits.
  Future<bool>? manualSave;
  final _pending = <int, Completer<dynamic>>{};
  Process? _process;
  Future<void>? _starting;
  int _nextId = 0;

  Future<void> connect() {
    if (_process != null) return Future.value();
    return _starting ??= _start().whenComplete(() => _starting = null);
  }

  Future<void> _start() async {
    final process = await Process.start('pythonw.exe', [
      '-B',
      '-X',
      'utf8',
      '-u',
      worker.path,
      if (dataDirectory != null) ...['--data-dir', dataDirectory!.path],
    ], workingDirectory: worker.parent.path);
    _process = process;
    process.stdin.encoding = utf8;
    final errors = StringBuffer();
    process.stderr.transform(utf8.decoder).listen(errors.write);
    process.stdin.done.ignore();
    void disconnected(Object reason) {
      if (!identical(_process, process)) return;
      _process = null;
      for (final response in _pending.values) {
        response.completeError(reason);
      }
      _pending.clear();
    }

    process.stdout
        .transform(utf8.decoder)
        .transform(const LineSplitter())
        .listen(
          (line) {
            final reply = jsonDecode(line) as IdeaRow;
            if (reply.containsKey('modelRequest')) {
              unawaited(_answerModel(process, reply));
              return;
            }
            final response = _pending.remove(reply['id'])!;
            if (reply.containsKey('error')) {
              response.completeError(StateError(reply['error'] as String));
            } else {
              response.complete(reply['value']);
            }
          },
          onError: disconnected,
          onDone: () {
            final message = errors.toString().trim().split('\n').last;
            disconnected(
              StateError(message.isEmpty ? '本地 Idea 工作进程已退出。' : message),
            );
          },
        );
  }

  Future<void> _answerModel(Process process, IdeaRow frame) async {
    final result = <String, dynamic>{'modelResponse': frame['modelRequest']};
    try {
      if (frame['native'] case final IdeaRow op) {
        result['text'] = jsonEncode(await native!(op));
      } else {
        final complete = completeModel;
        if (complete == null) throw StateError('未连接启动器聊天模型。');
        result['text'] = await complete(frame);
        if (frame['usage'] case final Map usage) result['usage'] = usage;
      }
    } catch (error) {
      result['error'] = error.toString();
    }
    if (identical(_process, process)) process.stdin.writeln(jsonEncode(result));
  }

  Future<dynamic> request(
    String path, {
    IdeaRow? body,
    Map<String, String>? query,
  }) async {
    if (path == 'constellation/styles' && readStyles != null) {
      return await readStyles!();
    }
    if (path == 'workshop/models') return await readModels!();
    await connect();
    final process = _process;
    if (process == null) throw StateError('本地 Idea 工作进程未能启动。');
    final id = ++_nextId;
    final usesRoster = switch (path) {
      'ideas/ocs' => true,
      'manual/deal' || 'manual/reroll' => body?['useOC'] != false,
      'manual/pin' => body?['target'] == 'new' && body?['useOC'] != false,
      'constellation/plan' || 'constellation/reroll' => body?['noCast'] != true,
      _ => false,
    };
    final needsWriter =
        path == 'constellation/draw' || path == 'constellation/write';
    final line = jsonEncode({
      'id': id,
      'path': path,
      'body': ?(needsWriter
          ? {...?body, 'writerPreset': await readWriterPreset!()}
          : body),
      'query': ?query,
      if (usesRoster && readOcEntries != null)
        'ocEntries': await readOcEntries!(),
      if (needsWriter) 'styles': await readStyles!(),
      if (importFrom != null) 'importFrom': importFrom,
    });
    final reply = Completer<dynamic>();
    _pending[id] = reply;
    process.stdin.writeln(line);
    return reply.future;
  }

  Future<Uint8List> image(String id) async =>
      base64Decode(await request('constellation/image/$id') as String);

  Future<void> close() async {
    final process = _process;
    if (process == null) return;
    await process.stdin.close();
    await process.exitCode;
  }
}
