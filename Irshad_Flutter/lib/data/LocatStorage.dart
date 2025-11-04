import 'package:hive/hive.dart';

abstract class LocalStorage<T> {
  Future<void> addItem(T item);
  Future<List<T>> allItem();
  Future<void> clearList();
  Future<void> delete(int key);
  Future<void> addAllItems(List<T> items);
}

class HiveLocalStore<T> extends LocalStorage<T> {
  final String boxName;

  HiveLocalStore(this.boxName);
  @override
  Future<void> addItem(T item) async {
    final box = await Hive.openBox<T>(boxName);
    await box.add(item);
  }

  @override
  Future<List<T>> allItem() async {
    final box = await Hive.openBox<T>(boxName);
    return box.values.toList();
  }

  @override
  Future<void> addAllItems(List<T> items) async {
    final box = await Hive.openBox<T>(boxName);
    await box.clear(); // köhnələri silmək istəsən
    await box.addAll(items);
  }

  @override
  Future<void> clearList() async {
    final box = await Hive.openBox<T>(boxName);
    await box.clear();
  }

  @override
  Future<void> delete(int key) async {
    final box = await Hive.openBox<T>(boxName);
    await box.delete(key); // index yox, key!
  }
}
