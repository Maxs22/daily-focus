import 'package:get_storage/get_storage.dart';

import 'routine_repository.dart';

/// [RoutineStore] backed by the app's GetStorage box.
class GetStorageRoutineStore implements RoutineStore {
  GetStorageRoutineStore([GetStorage? box]) : _box = box ?? GetStorage();
  final GetStorage _box;

  @override
  String? read(String key) => _box.read<String>(key);

  @override
  void write(String key, String value) => _box.write(key, value);
}
