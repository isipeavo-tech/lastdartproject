import 'package:employee_manager/services/movie_service.dart';
import 'package:employee_manager/services/logger_service.dart';
import 'package:employee_manager/storage/binary_storage.dart';
import 'package:employee_manager/storage/repository.dart';
import 'package:employee_manager/models/movie.dart';
import 'package:employee_manager/menu/menu.dart';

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
