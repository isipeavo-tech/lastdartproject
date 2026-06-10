import 'dart:io';
import '../models/movie.dart';
import '../models/enums.dart';
import '../services/movie_service.dart';
import '../services/logger_service.dart';
import '../services/report_service.dart';
import '../exceptions/app_exceptions.dart';

class Menu {
  final MovieService _movieService;
  final LoggerService _loggerService;

  Menu(this._movieService, this._loggerService);

  Future<void> run() async {
    _loggerService.log(ActionType.start, 'Приложение запущено');
    bool running = true;
    while (running) {
      _displayMenu();
      final choice = _readInput('Выберите действие: ');
      try {
        switch (choice) {
          case '1':
            await _addMovie();
            break;
          case '2':
            await _removeMovie();
            break;
          case '3':
            await _editMovie();
            break;
          case '4':
            _searchMovies();
            break;
          case '5':
            _showAllMovies();
            break;
          case '6':
            _showStatistics();
            break;
          case '7':
            await _showLogs();
            break;
          case '8':
            await _generateReport();
            break;
          case '0':
            running = false;
            _loggerService.log(ActionType.exit, 'Приложение завершено');
            continue;
          default:
            print('Неверный выбор.');
        }
      } on ValidationException catch (e) {
        _logError('Ошибка валидации: $e');
        print('Ошибка: $e');
      } on NotFoundException catch (e) {
        _logError('Не найдено: $e');
        print('Ошибка: $e');
      } catch (e) {
        _logError('Неожиданная ошибка: $e');
        print('Неожиданная ошибка: $e');
      }
    }
  }

  void _logError(String msg) => _loggerService.log(ActionType.error, msg);

  void _displayMenu() {
    final count = _movieService.count;
    print('\nОНЛАЙН-КИНОТЕАТР');
    print('  1. Добавить фильм');
    print('  2. Удалить фильм (по ID)');
    print('  3. Редактировать фильм');
    print('  4. Поиск фильмов');
    print('  5. Показать все (с сортировкой)');
    print('  6. Статистика');
    print('  7. Показать логи');
    print('  8. Асинхронный отчёт (изолят)');
    print('  0. Выход');
    print('  Статус: $count фильм(ов) в коллекции');
  }

  String _readInput(String prompt) {
    stdout.write(prompt);
    return stdin.readLineSync()?.trim() ?? '';
  }

  int _readInt(String prompt) {
    final input = _readInput(prompt);
    final v = int.tryParse(input);
    if (v == null) throw ValidationException('Неверное число: "$input"');
    return v;
  }

  double _readDouble(String prompt) {
    final input = _readInput(prompt);
    final v = double.tryParse(input.replaceAll(',', '.'));
    if (v == null) throw ValidationException('Неверное число: "$input"');
    return v;
  }

  bool _readYesNo(String prompt) {
    final input = _readInput(prompt).toLowerCase();
    if (input == 'y' || input == 'yes' || input == '1' || input == 'true' ||
        input == 'д' || input == 'да') {
      return true;
    }
    if (input == 'n' || input == 'no' || input == '0' || input == 'false' ||
        input == 'н' || input == 'нет') {
      return false;
    }
    throw ValidationException('Используйте д/н (y/n).');
  }

  Genre _selectGenre(String prompt) {
    print('Жанры:');
    for (var g in Genre.values) {
      print('  ${g.index}. ${g.displayName}');
    }
    final idx = _readInt(prompt);
    if (idx < 0 || idx >= Genre.values.length) {
      throw ValidationException('Неверный индекс жанра.');
    }
    return Genre.values[idx];
  }

  AgeRating _selectAgeRating(String prompt) {
    print('Возрастной рейтинг:');
    for (var a in AgeRating.values) {
      print('  ${a.index}. ${a.displayName}');
    }
    final idx = _readInt(prompt);
    if (idx < 0 || idx >= AgeRating.values.length) {
      throw ValidationException('Неверный индекс возрастного рейтинга.');
    }
    return AgeRating.values[idx];
  }

  Future<void> _addMovie() async {
    print('\nДобавление фильма');
    final title = _readInput('Название: ');
    if (title.isEmpty) throw ValidationException('Название не может быть пустым.');
    final year = _readInt('Год выпуска: ');
    if (year < 1895 || year > DateTime.now().year) {
      throw ValidationException('Год должен быть от 1895 до ${DateTime.now().year}.');
    }
    final rating = _readDouble('Рейтинг (0-10): ');
    if (rating < 0 || rating > 10) throw ValidationException('Рейтинг должен быть от 0 до 10.');
    print('Доступен (д/н): ');
    final isAvailable = _readYesNo('');
    final genre = _selectGenre('Жанр: ');
    final ageRating = _selectAgeRating('Возрастной рейтинг: ');
    print('Режиссёр (необязательно, Enter для пропуска): ');
    final dirRaw = _readInput('> ');
    final director = dirRaw.isEmpty ? null : dirRaw;

    final movie = _movieService.addMovie(
      title: title,
      year: year,
      rating: rating,
      isAvailable: isAvailable,
      genre: genre,
      ageRating: ageRating,
      director: director,
    );
    await _movieService.saveToFile();
    print('Фильм добавлен! ID: ${movie.id}');
  }

  Future<void> _removeMovie() async {
    print('\nУдаление фильма');
    final id = _readInt('ID фильма: ');
    _movieService.removeMovie(id);
    await _movieService.saveToFile();
    print('Фильм ID=$id удалён.');
  }

  Future<void> _editMovie() async {
    print('\nРедактирование фильма');
    final id = _readInt('ID фильма: ');

    final movie = _movieService.getMovie(id);
    if (movie == null) {
      _logError('Редактирование не удалось: ID=$id не найден');
      print('Фильм ID=$id не найден.');
      return;
    }

    print('Текущие данные: ID=$id Название=${movie.title} Год=${movie.year} '
        'Рейтинг=${movie.rating} Доступен=${movie.isAvailable ? "да" : "нет"} '
        'Жанр=${movie.genre.displayName} Возраст=${movie.ageRating.displayName} '
        'Режиссёр=${movie.director ?? "нет"}');
    print('Введите новые значения (Enter чтобы оставить текущее):');

    final title = _readInput('Название [${movie.title}]: ');
    if (title.isNotEmpty) movie.title = title;

    final yearStr = _readInput('Год [${movie.year}]: ');
    if (yearStr.isNotEmpty) {
      final y = int.tryParse(yearStr);
      if (y == null || y < 1895 || y > DateTime.now().year) {
        throw ValidationException('Год должен быть от 1895 до ${DateTime.now().year}.');
      }
      movie.year = y;
    }

    final ratingStr = _readInput('Рейтинг [${movie.rating}]: ');
    if (ratingStr.isNotEmpty) {
      final r = double.tryParse(ratingStr.replaceAll(',', '.'));
      if (r == null || r < 0 || r > 10) throw ValidationException('Рейтинг от 0 до 10.');
      movie.rating = r;
    }

    final availStr =
        _readInput('Доступен (д/н) [${movie.isAvailable ? "д" : "н"}]: ');
    if (availStr.isNotEmpty) {
      final a = availStr.toLowerCase();
      if (a == 'д' || a == 'да' || a == 'y' || a == 'yes') movie.isAvailable = true;
      else if (a == 'н' || a == 'нет' || a == 'n' || a == 'no') movie.isAvailable = false;
      else throw ValidationException('Используйте д/н.');
    }

    print('Жанры:');
    for (var g in Genre.values) {
      print('  ${g.index}. ${g.displayName}');
    }
    final genreStr = _readInput('Жанр [${movie.genre.index}]: ');
    if (genreStr.isNotEmpty) {
      final gi = int.tryParse(genreStr);
      if (gi == null || gi < 0 || gi >= Genre.values.length) {
        throw ValidationException('Неверный индекс жанра.');
      }
      movie.genre = Genre.values[gi];
    }

    print('Возрастной рейтинг:');
    for (var a in AgeRating.values) {
      print('  ${a.index}. ${a.displayName}');
    }
    final ageStr = _readInput('Возрастной рейтинг [${movie.ageRating.index}]: ');
    if (ageStr.isNotEmpty) {
      final ai = int.tryParse(ageStr);
      if (ai == null || ai < 0 || ai >= AgeRating.values.length) {
        throw ValidationException('Неверный индекс возрастного рейтинга.');
      }
      movie.ageRating = AgeRating.values[ai];
    }

    final director = _readInput('Режиссёр [${movie.director ?? "нет"}]: ');
    if (director.isNotEmpty) movie.director = director;

    _movieService.updateMovie(movie);
    await _movieService.saveToFile();
    print('Фильм ID=$id обновлён.');
  }

  void _searchMovies() {
    print('\nПоиск фильмов');
    final query = _readInput('Поиск по названию: ');
    if (query.isEmpty) return;
    final results = _movieService.searchByTitle(query);
    if (results.isEmpty) {
      print('Ничего не найдено по запросу "$query".');
      _loggerService.log(
          ActionType.search, 'Поиск: "$query" - результатов нет');
      return;
    }
    _loggerService.log(
        ActionType.search, 'Поиск: "$query" - ${results.length} результатов');
    _displayMovies(results);
  }

  void _showAllMovies() {
    print('\nВсе фильмы');
    final movies = _movieService.getAllMovies();
    if (movies.isEmpty) {
      print('Коллекция пуста.');
      _loggerService.log(ActionType.list, 'Список всех - пусто');
      return;
    }
    movies.sort((a, b) => a.id.compareTo(b.id));
    _displayMovies(movies);
    _loggerService.log(ActionType.list, 'Список ${movies.length} фильмов');
  }

  void _displayMovies(List<Movie> list) {
    print('${"ID".padRight(4)} ${"Название".padRight(24)} '
        '${"Год".padRight(6)} ${"Рейтинг".padRight(8)} '
        '${"Доступен".padRight(9)} ${"Жанр".padRight(14)} '
        '${"Возраст".padRight(7)} ${"Режиссёр"}');
    for (var m in list) {
      print('${m.id.toString().padRight(4)} '
          '${m.title.padRight(24)} '
          '${m.year.toString().padRight(6)} '
          '${m.rating.toString().padRight(8)} '
          '${(m.isAvailable ? "Да" : "Нет").padRight(9)} '
          '${m.genre.displayName.padRight(14)} '
          '${m.ageRating.displayName.padRight(7)} '
          '${m.director ?? "-"}');
    }
    print('Всего: ${list.length} фильм(ов)');
  }

  void _showStatistics() {
    print('\nСтатистика');
    final all = _movieService.getAllMovies();
    _loggerService.log(ActionType.stats, 'Просмотр статистики');
    if (all.isEmpty) {
      print('Нет фильмов.');
      return;
    }
    final total = all.length;
    final avgRating = all.map((m) => m.rating).reduce((a, b) => a + b) / total;
    final sortedRatings = all.map((m) => m.rating).toList()..sort();
    final sortedYears = all.map((m) => m.year).toList()..sort();
    final available = all.where((m) => m.isAvailable).length;
    final best = all.reduce((a, b) => a.rating >= b.rating ? a : b);

    print('Всего: $total');
    print('Средний рейтинг: ${avgRating.toStringAsFixed(1)}');
    print('Рейтинг: ${sortedRatings.first} - ${sortedRatings.last}');
    print('Годы выпуска: ${sortedYears.first} - ${sortedYears.last}');
    print('Доступно: $available | Недоступно: ${total - available}');
    print('Лучший фильм: ${best.title} (${best.rating})');

    print('\nПо жанрам:');
    for (var g in Genre.values) {
      final c = all.where((m) => m.genre == g).length;
      if (c > 0) print('  ${g.displayName}: $c');
    }
    print('\nПо возрастному рейтингу:');
    for (var a in AgeRating.values) {
      final c = all.where((m) => m.ageRating == a).length;
      if (c > 0) print('  ${a.displayName}: $c');
    }
  }

  Future<void> _showLogs() async {
    print('\nПоследние логи');
    _loggerService.log(ActionType.viewLogs, 'Просмотр логов');
    try {
      final lines = await _loggerService.getLastLines(50);
      if (lines.isEmpty) {
        print('Логов нет.');
        return;
      }
      for (var line in lines) {
        print(line);
      }
    } catch (e) {
      _logError('Не удалось прочитать логи: $e');
      print('Ошибка чтения логов: $e');
    }
  }

  Future<void> _generateReport() async {
    print('\nАсинхронный отчёт');
    print('Генерация отчёта... (меню остаётся отзывчивым)');
    _loggerService.log(ActionType.report, 'Генерация асинхронного отчёта');
    final movies = _movieService.getAllMovies();
    final report = await ReportService.generateReport(movies);
    print('\n$report');
    print('Отчёт сгенерирован!');
  }
}
