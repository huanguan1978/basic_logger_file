# basic_logger_file

[![pub package](https://img.shields.io/pub/v/basic_logger_file.svg)](https://pub.dev/packages/basic_logger_file)
[![likes](https://img.shields.io/pub/likes/basic_logger_file)](https://pub.dev/packages/basic_logger_file)
[![license](https://img.shields.io/badge/license-MIT-blue.svg)](https://github.com/huanguan1978/basic_logger_file/blob/main/LICENSE)

A lightweight, high-performance file output logger extension for [basic_logger](https://pub.dev/packages/basic_logger). 

Works seamlessly across both **pure Dart** (CLI tools, server-side backends) and **Flutter** applications on any non-web platform with `dart:io` support (**Android, iOS, Linux, macOS, and Windows**).

---

## Features

- 🎯 **Pure Dart & Flutter Ready**: Zero Flutter SDK dependency. Runs anywhere `dart:io` is supported—standalone CLI tools, backend servers (Serverpod, Dart Frog, Shelf), and Flutter desktop/mobile apps.
- 📅 **Daily Log Rotation**: Automatically rotates log files daily using date stamps (e.g., `YYYY-MM-DD.log`).
- ⚡ **Buffered Asynchronous I/O**: Batches log records in memory before writing to disk to minimize I/O overhead.
- 🗂 **Categorization & Filtering**: Supports custom file extensions (e.g., `_sql.log`), target directories, and logger name filtering.
- 🪶 **Minimal Dependencies**: Depends only on `basic_logger`. Drops direct dependencies on `package:path` (via built-in `joinPath`) and `package:logging` (via `basic_logger/logging.dart`), eliminating version conflicts and bloat.
- 🛠 **Built-in `joinPath`**: Lightweight, cross-platform path joining helper—no need to pull in `package:path` for simple path operations.

---

## Getting Started

Add the dependency to your project:

```shell
dart pub add basic_logger_file
# or for Flutter
flutter pub add basic_logger_file
```

---

## Usage

### Quick Start

```dart
import 'package:basic_logger_file/basic_logger.dart';
import 'package:basic_logger_file/basic_logger_file.dart';

void main() {
  Logger.root.level = Level.ALL;
  final basicLogger = BasicLogger('main');

  // Attach FileOutputLogger (default bufferSize: 100)
  basicLogger.attachLogger(FileOutputLogger(basicLogger.name));

  // Output to all attached loggers
  basicLogger.info('hello world');

  // Manually flush memory buffer to disk when needed
  basicLogger.output();

  // Written to ./YYYY-MM-DD.log:
  // 2026-11-05 10:15:30.123 [INFO] main: hello world
}
```

---

## Configuration & Options

### `FileOutputLogger` Parameters

| Parameter | Type | Default | Description |
| :--- | :--- | :--- | :--- |
| `parentName` | `String` | *(required)* | Name of the parent logger to listen to. |
| `selfname` | `String` | `'file'` | Name identifier for this file logger instance. |
| `selfonly` | `bool` | `false` | If `true`, captures only records emitted directly by this logger. |
| `dir` | `String` | `'.'` | Output directory for log files. |
| `ext` | `String` | `'.log'` | Custom file extension (e.g., `_error.log`). |
| `bufferSize` | `int` | `100` | Number of records to buffer before auto-flushing to disk. |
| `onError` | `void Function(Object, StackTrace)?` | `null` | Handles asynchronous errors while creating the directory or writing a log file. Failed batches remain buffered for retry. |

When using this package, `BasicLogger`, `Logger`, and `Level` can be imported
without declaring `basic_logger` directly:

```dart
import 'package:basic_logger_file/basic_logger.dart';
```

### Handling File Output Errors

On resource-constrained devices, the system may reclaim an app's cache
directory and log files. The next `output()` call recreates the missing
directory before writing buffered records.

Use `onError` to record an error if directory creation or file writing still
fails. The failed batch remains buffered for the next retry:

```dart
final fileOutputLogger = FileOutputLogger(
  basicLogger.name,
  dir: logDirectory,
  onError: (error, stackTrace) {
    basicLogger.severe(
      'File log output failed: $error',
      error,
      stackTrace,
    );
  },
);
```

`onError` is useful for reporting reclaimed cache directories, insufficient
storage, or file creation failures. Do not call the same
`FileOutputLogger.output()` from the callback, as this may cause repeated
write attempts. Keep important logs outside the system-reclaimable cache
directory when persistence is required.

### Examples

#### 1. Custom Directory & Flutter Integration

Use with `path_provider` in Flutter and the built-in `joinPath` utility:

```dart
import 'dart:io';
import 'package:path_provider/path_provider.dart';
import 'package:basic_logger_file/basic_logger_file.dart';

final appDocDir = await getApplicationDocumentsDirectory();
final logDir = joinPath(appDocDir.path, 'logs');

// Ensure directory exists (createSync is idempotent)
Directory(logDir).createSync(recursive: true);

basicLogger.attachLogger(FileOutputLogger(
  basicLogger.name,
  dir: logDir,
));
```

#### 2. Custom Buffer Size

```dart
basicLogger.attachLogger(FileOutputLogger(
  basicLogger.name,
  bufferSize: 200, // Flushes to disk every 200 records
));
```

#### 3. Log Categorization by Extension

```dart
// Generates: YYYY-MM-DD_sql.log
basicLogger.attachLogger(FileOutputLogger(
  basicLogger.name,
  ext: '_sql.log',
));
```

---

## Utility: `joinPath`

This package exports a standalone `joinPath` helper so you don't need to add `package:path` for simple path joining:

```dart
import 'package:basic_logger_file/basic_logger_file.dart';

// Automatically handles separators across POSIX and Windows:
final path1 = joinPath('logs', 'app.log');  // 'logs/app.log' or r'logs\app.log'
final path2 = joinPath('logs/', 'app.log'); // 'logs/app.log' (no duplicate slashes)
final path3 = joinPath('.', 'app.log');     // 'app.log'
```
