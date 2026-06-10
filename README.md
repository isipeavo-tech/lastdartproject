Онлайн-кинотеатр

Консольное приложение для управления коллекцией фильмов.

Описание предметной области

Приложение управляет фильмами онлайн-кинотеатра. Каждый фильм имеет следующие поля:
- id (int) - уникальный автоинкрементный идентификатор
- title (String) - название фильма
- year (int) - год выпуска
- rating (double) - рейтинг (0.0-10.0)
- isAvailable (bool) - доступен ли для просмотра
- genre (enum Genre) - жанр
- ageRating (enum AgeRating) - возрастной рейтинг
- director (String?) - режиссёр

Перечисления:
Genre: action (Боевик), comedy (Комедия), drama (Драма), horror (Ужасы), scifi (Фантастика), thriller (Триллер)
AgeRating: g (0+), pg13 (13+), pg16 (16+), pg18 (18+)

Спецификация бинарного формата data.bin

Файл содержит сериализованную коллекцию. Все целые числа в big-endian.

Структура файла:
- 4 байта: count (int32) - количество записей
- Далее для каждой записи:
  - 4 байта: record_length (uint32) - длина данных записи
  - N байт: record_data

Структура записи фильма:
- 4 байта: id (int32)
- 4 байта: title_length (uint32)
- N байт: title (UTF-8)
- 4 байта: year (int32)
- 8 байт: rating (float64, IEEE 754)
- 1 байт: isAvailable (0x00 или 0x01)
- 1 байт: genre (индекс в enum)
- 1 байт: ageRating (индекс в enum)
- 1 байт: director_flag (0x00=null, 0x01=присутствует)
- если присутствует: 4 байта director_length (uint32) + M байт director (UTF-8)

Структура проекта

employee_manager/
  bin/
    main.dart
  lib/
    models/
      enums.dart
      identifiable.dart
      movie.dart
    exceptions/
      app_exceptions.dart
    storage/
      repository.dart
      binary_storage.dart
    services/
      logger_service.dart
      movie_service.dart
      report_service.dart
    menu/
      menu.dart
  data.bin
  logs.txt
  pubspec.yaml
  README.md

Сборка и запуск

Требования: Dart SDK 3.0.0+

Запуск:
cd employee_manager
dart run bin/main.dart

Компиляция:
dart compile exe bin/main.dart -o online_cinema
./online_cinema

Первый запуск:
При первом запуске файл data.bin отсутствует. Приложение создаёт пустой файл, записывает событие в лог, добавляет 5 тестовых фильмов и сохраняет их в data.bin.

Возможности:
- Добавление фильма с валидацией полей
- Удаление фильма по ID
- Редактирование полей фильма
- Поиск фильмов по названию
- Список всех фильмов с сортировкой по ID
- Статистика (средний рейтинг, распределение по жанрам и возрасту)
- Просмотр логов
- Асинхронный отчёт в отдельном изоляте (не блокирует меню)
- Все действия логируются асинхронно через изолят
