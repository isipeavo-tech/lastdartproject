import '../models/identifiable.dart';
import '../exceptions/app_exceptions.dart';

class Repository<T extends Identifiable> {
  final Map<int, T> _items = {};
  int _nextId = 1;

  int get count => _items.length;
  int get nextId => _nextId;

  T add(T item) {
    _items[item.id] = item;
    if (item.id >= _nextId) {
      _nextId = item.id + 1;
    }
    return item;
  }

  T remove(int id) {
    final item = _items.remove(id);
    if (item == null) throw NotFoundException('Object with ID=$id not found');
    return item;
  }

  void update(T item) {
    if (!_items.containsKey(item.id)) {
      throw NotFoundException('Object with ID=${item.id} not found');
    }
    _items[item.id] = item;
  }

  T? getById(int id) => _items[id];

  List<T> getAll() => _items.values.toList();

  void loadFromList(List<T> items) {
    _items.clear();
    for (var item in items) {
      _items[item.id] = item;
    }
    if (items.isNotEmpty) {
      _nextId = items.map((e) => e.id).reduce((a, b) => a > b ? a : b) + 1;
    } else {
      _nextId = 1;
    }
  }
}
