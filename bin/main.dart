import 'package:lastdartproject/services/movie_service.dart';
import 'package:lastdartproject/services/logger_service.dart';
import 'package:lastdartproject/storage/binary_storage.dart';
import 'package:lastdartproject/storage/repository.dart';
import 'package:lastdartproject/models/movie.dart';
import 'package:lastdartproject/menu/menu.dart';

Future<void> main() async {
  final logger = LoggerService(logFilePath: 'logs.txt');
  await logger.init();

  final storage = BinaryStorage<Movie>(
    filePath: 'data.bin',
    encoder: (m) => m.toBytes(),
    decoder: Movie.fromBytes,
  );

  final repository = Repository<Movie>();
  final movieService = MovieService(
    repository: repository,
    storage: storage,
    logger: logger,
  );

  await movieService.loadFromFile();

  if (movieService.count == 0) {
    movieService.populateTestData();
    await movieService.saveToFile();
  }

  final menu = Menu(movieService, logger);
  await menu.run();

  await logger.dispose();
}
