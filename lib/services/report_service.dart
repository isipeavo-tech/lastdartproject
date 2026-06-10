import 'dart:isolate';
import '../models/movie.dart';
import '../models/enums.dart';

class ReportService {
  static Future<String> generateReport(List<Movie> movies) async {
    final receivePort = ReceivePort();
    final data = movies.map((m) => m.toMap()).toList();
    await Isolate.spawn(_reportIsolateEntry, [receivePort.sendPort, data]);
    return await receivePort.first as String;
  }

  static void _reportIsolateEntry(List<Object> args) {
    final sendPort = args[0] as SendPort;
    final data = args[1] as List<dynamic>;
    final movies =
        data.map((m) => Movie.fromMap(m as Map<String, dynamic>)).toList();
    final total = movies.length;

    if (total == 0) {
      sendPort.send('Нет фильмов для отчёта.');
      return;
    }

    final avgRating =
        movies.map((m) => m.rating).reduce((a, b) => a + b) / total;
    final sortedRatings = movies.map((m) => m.rating).toList()..sort();
    final sortedYears = movies.map((m) => m.year).toList()..sort();
    final available = movies.where((m) => m.isAvailable).length;

    final genreCount = <String, int>{};
    for (var g in Genre.values) {
      final c = movies.where((m) => m.genre == g).length;
      if (c > 0) genreCount[g.displayName] = c;
    }

    final ageCount = <String, int>{};
    for (var a in AgeRating.values) {
      final c = movies.where((m) => m.ageRating == a).length;
      if (c > 0) ageCount[a.displayName] = c;
    }

    final best = movies.reduce(
        (a, b) => a.rating >= b.rating ? a : b);

    final buf = StringBuffer();
    buf.writeln('Отчёт по фильмотеке');
    buf.writeln('Всего фильмов: $total');
    buf.writeln('Средний рейтинг: ${avgRating.toStringAsFixed(1)}');
    buf.writeln('Рейтинг: ${sortedRatings.first} - ${sortedRatings.last}');
    buf.writeln('Годы выпуска: ${sortedYears.first} - ${sortedYears.last}');
    buf.writeln('Доступно: $available | Недоступно: ${total - available}');
    buf.writeln('Лучший фильм: ${best.title} (${best.rating})');
    buf.writeln();
    buf.writeln('По жанрам:');
    for (var e in genreCount.entries) {
      buf.writeln('  ${e.key}: ${e.value}');
    }
    buf.writeln();
    buf.writeln('По возрастному рейтингу:');
    for (var e in ageCount.entries) {
      buf.writeln('  ${e.key}: ${e.value}');
    }
    sendPort.send(buf.toString());
  }
}
