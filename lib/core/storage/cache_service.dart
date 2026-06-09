class CacheService {
  final Map<String, Object?> _memory = {};

  T? get<T>(String key) => _memory[key] as T?;
  void set<T>(String key, T value) => _memory[key] = value;
  void remove(String key) => _memory.remove(key);
  void clear() => _memory.clear();
}
