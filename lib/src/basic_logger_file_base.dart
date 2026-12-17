part of '../basic_logger_file.dart';

/// output to file, use io
final class FileOutputLogger extends OutputLogger {
  final List<LogRecord> _buffer = [];
  int _bufferSize = 10;
  String _dir = '';
  String _ext = '';
  bool _isWriting = false;
  late final String __logName;
  final void Function(Object error, StackTrace stackTrace)? onError;

  FileOutputLogger(
    String parentName, {
    String selfname = 'file',
    bool selfonly = false,
    String dir = '.',
    String ext = '.log',
    int bufferSize = 100,
    this.onError,
  }) : super(parentName, selfname: selfname, listening: false) {
    _bufferSize = bufferSize;
    _dir = dir;
    _ext = ext;

    __logName = '$parentName.$selfname';
    Logger(parentName).onRecord.listen((LogRecord logRec) {
      if (selfonly) {
        if (__logName == logRec.loggerName) _buffer.add(logRec);
      } else {
        if (parentName == logRec.loggerName) _buffer.add(logRec);
      }

      if (_buffer.length >= _bufferSize) output();
    });
  }

  @override
  String Function(LogRecord logRec) get format =>
      (logRec) => '${logRec.time} $logRec \n';

  @override
  String get name => __logName;

  /// output LogRecord form buffer
  @override
  void output([LogRecord? record]) {
    if (_buffer.isEmpty || _isWriting) return;

    _isWriting = true;
    final batch = List<LogRecord>.of(_buffer);
    _buffer.clear();
    final content = batch.map(format).join();
    final logfile = joinPath(
      _dir,
      '${DateTime.now().toLocal().toString().substring(0, 10)}$_ext',
    );

    unawaited(
      Directory(_dir)
          .create(recursive: true)
          .then(
            (_) => File(
              logfile,
            ).writeAsString(content, mode: FileMode.writeOnlyAppend),
          )
          .then<void>((_) => _isWriting = false)
          .catchError((Object error, StackTrace stackTrace) {
        _isWriting = false;
        _buffer.insertAll(0, batch);
        try {
          onError?.call(error, stackTrace);
        } catch (_) {
          // Error handlers must not break subsequent logging attempts.
        }
      }),
    );
  }
}
