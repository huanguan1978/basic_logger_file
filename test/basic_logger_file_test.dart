import 'dart:io';

import 'package:basic_logger_file/basic_logger_file.dart';
import 'package:basic_logger/basic_logger.dart';
import 'package:basic_logger/logging.dart';

import 'package:test/test.dart';

void main() {
  group('A group of tests', () {
    final named = 'main';
    final basicLogger = BasicLogger('main');

    final namedFileLogger = '$named.basicFileLogger';
    final fileOutputLogger = FileOutputLogger(
      basicLogger.name,
      selfname: 'basicFileLogger',
    );
    // ignore: unused_local_variable
    final fileLogger = basicLogger.attachLogger(fileOutputLogger);

    setUp(() {
      // Additional setup goes here.
    });

    test('basicLogger singleton', () {
      expect(basicLogger.name, equals(named));
    });
    test('basicLogger, FileOutputLogger, exists', () {
      expect(fileOutputLogger.name, equals(namedFileLogger));
    });

    test('joinPath behaves correctly across edge cases', () {
      expect(joinPath('.', 'test.log'), equals('test.log'));
      expect(joinPath('', 'test.log'), equals('test.log'));
      expect(joinPath('logs/', 'test.log'), equals('logs/test.log'));
      expect(joinPath(r'logs\', 'test.log'), equals(r'logs\test.log'));
    });

    test('writes to the configured directory', () async {
      final logDirectory = Directory.systemTemp.createTempSync(
        'basic_logger_file_',
      );
      addTearDown(() => logDirectory.deleteSync(recursive: true));

      final loggerName =
          'configured_directory_${DateTime.now().microsecondsSinceEpoch}';
      FileOutputLogger(loggerName, dir: logDirectory.path, bufferSize: 1);
      Logger.root.level = Level.ALL;

      Logger(loggerName).info('written to configured directory');

      final expectedFile = File(
        '${logDirectory.path}/${DateTime.now().toLocal().toString().substring(0, 10)}.log',
      );
      for (var attempt = 0; attempt < 40; attempt++) {
        if (expectedFile.existsSync() && expectedFile.lengthSync() > 0) {
          break;
        }
        await Future<void>.delayed(const Duration(milliseconds: 25));
      }

      expect(
        expectedFile.readAsStringSync(),
        contains('written to configured directory'),
      );
    });
  });
}
