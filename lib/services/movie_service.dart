import '../models/movie.dart';
import '../models/enums.dart';
import '../storage/repository.dart';
import '../storage/binary_storage.dart';
import '../exceptions/app_exceptions.dart';
import 'logger_service.dart';

class MovieService {
  final Repository<Movie> _repository;
  final BinaryStorage<Movie> _storage;
  final LoggerService _logger;

  MovieService({
    required Repository<Movie> repository,
    required BinaryStorage<Movie> storage,
    required LoggerService logger,
  })  : _repository = repository,
        _storage = storage,
        _logger = logger;

  Future<void> loadFromFile() async {
    try {
      final items = await _storage.load();
      _repository.loadFromList(items);
    } on StorageException {
      _logger.log(ActionType.start, 'Файл data.bin не найден, создан новый');
    }
  }

  Future<void> saveToFile() async {
    await _storage.save(_repository.getAll());
  }

  Movie addMovie({
    required String title,
    required int year,
    required double rating,
    required bool isAvailable,
    required Genre genre,
    required AgeRating ageRating,
    String? director,
  }) {
    final id = _repository.nextId;
    final movie = Movie(
      id: id,
      title: title,
      year: year,
      rating: rating,
      isAvailable: isAvailable,
      genre: genre,
      ageRating: ageRating,
      director: director,
    );
    _repository.add(movie);
    _logger.log(ActionType.add, 'Добавлен фильм ID=$id');
    return movie;
  }

  void removeMovie(int id) {
    _repository.remove(id);
    _logger.log(ActionType.delete, 'Удалён фильм ID=$id');
  }

  Movie updateMovie(Movie movie) {
    _repository.update(movie);
    _logger.log(ActionType.edit, 'Изменён фильм ID=${movie.id}');
    return movie;
  }

  Movie? getMovie(int id) => _repository.getById(id);

  List<Movie> getAllMovies() => _repository.getAll();

  List<Movie> searchByTitle(String query) {
    return _repository
        .getAll()
        .where((m) => m.title.toLowerCase().contains(query.toLowerCase()))
        .toList();
  }

  int get count => _repository.count;

  void populateTestData() {
    if (_repository.count > 0) return;
    int id = _repository.nextId;
    final testData = [
      Movie(
        id: id++,
        title: 'Начало',
        year: 2010,
        rating: 8.8,
        isAvailable: true,
        genre: Genre.scifi,
        ageRating: AgeRating.pg16,
        director: 'Кристофер Нолан',
      ),
      Movie(
        id: id++,
        title: 'Побег из Шоушенка',
        year: 1994,
        rating: 9.3,
        isAvailable: true,
        genre: Genre.drama,
        ageRating: AgeRating.pg16,
        director: 'Фрэнк Дарабонт',
      ),
      Movie(
        id: id++,
        title: 'Зелёная миля',
        year: 1999,
        rating: 9.1,
        isAvailable: true,
        genre: Genre.drama,
        ageRating: AgeRating.pg16,
        director: 'Фрэнк Дарабонт',
      ),
      Movie(
        id: id++,
        title: 'Бойцовский клуб',
        year: 1999,
        rating: 8.7,
        isAvailable: false,
        genre: Genre.thriller,
        ageRating: AgeRating.pg18,
        director: 'Дэвид Финчер',
      ),
      Movie(
        id: id++,
        title: 'Корпорация монстров',
        year: 2001,
        rating: 8.1,
        isAvailable: true,
        genre: Genre.comedy,
        ageRating: AgeRating.g,
        director: null,
      ),
    ];
    for (var m in testData) {
      _repository.add(m);
    }
    _logger.log(
        ActionType.start, 'Добавлены тестовые данные: ${testData.length} фильмов');
  }
}
