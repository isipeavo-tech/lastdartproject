import 'dart:io';
import 'dart:isolate';
import 'dart:convert';
import '../exceptions/app_exceptions.dart';

enum ActionType {
  start,
  add,
  delete,
  edit,
  search,
  list,
  stats,
  viewLogs,
  report,
  exit,
  error
}

class LoggerService {
  SendPort? _sendPort;
  Isolate? _isolate;
  final String logFilePath;

  LoggerService({required this.logFilePath});

  Future<void> init() async {
    final receivePort = ReceivePort();
    _isolate = await Isolate.spawn(
      _logIsolateEntry,
      [receivePort.sendPort, logFilePath],
    );
    _sendPort = await receivePort.first as SendPort;
  }

  void log(ActionType action, String message) {
    final now = DateTime.now();
    final ts = '${now.year.toString().padLeft(4, '0')}-'
        '${now.month.toString().padLeft(2, '0')}-'
        '${now.day.toString().padLeft(2, '0')} '
        '${now.hour.toString().padLeft(2, '0')}:'
        '${now.minute.toString().padLeft(2, '0')}:'
        '${now.second.toString().padLeft(2, '0')}';
    final line = '[$ts] [${action.name.toUpperCase()}] $message';
    _sendPort?.send(line);
  }

  Future<List<String>> getLastLines(int n) async {
    final file = File(logFilePath);
    if (!await file.exists()) return [];
    try {
      final lines = <String>[];
      final stream =
          file.openRead().transform(utf8.decoder).transform(const LineSplitter());
      await for (var line in stream) {
        lines.add(line);
        if (lines.length > n) lines.removeAt(0);
      }
      return lines;
    } catch (e) {
      throw LogFileException('Failed to read log file: $e');
    }
  }

  Future<void> dispose() async {
    _isolate?.kill();
  }

  static void _logIsolateEntry(List<Object> args) {
    final mainSendPort = args[0] as SendPort;
    final filePath = args[1] as String;
    final receivePort = ReceivePort();
    mainSendPort.send(receivePort.sendPort);
    receivePort.listen((msg) {
      if (msg is String) {
        try {
          File(filePath).writeAsStringSync('$msg\n', mode: FileMode.append);
        } catch (e) {
          stderr.writeln('Warning: Failed to write log: $e');
        }
      }
    });
  }
}
