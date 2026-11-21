import 'package:synchronized/synchronized.dart';

/// In-memory cache with a time to live, registered as a GetIt singleton for
/// each type of data. See `app_caches.dart` for the available caches.
///
/// [get] decides on its own whether to return the cached value or to fetch it.
class AppCache<K extends Object, V extends Object> {
  final Duration ttl;
  final Future<V?> Function(K key) _fetch;
  final DateTime Function() _now = DateTime.now;

  final Map<K, ({V value, DateTime storedAt})> _entries = {};

  // Callers asking for the same key wait for the first request and then find
  // its result in the cache, without blocking the requests of the other keys
  final Map<K, Lock> _locks = {};

  AppCache({required this.ttl, required Future<V?> Function(K key) fetch})
    : _fetch = fetch;

  /// Returns the value from the cache or, if it's missing or expired, fetches
  /// it with the function given when the cache was created.
  ///
  /// Failed requests and null results aren't cached, so they're tried again
  /// the next time the value is requested.
  Future<V?> get(K key) {
    // Share the lock if the key is the same
    return _locks.putIfAbsent(key, Lock.new).synchronized(() async {
      final cached = _peek(key);
      if (cached != null) return cached;

      final value = await _fetch(key);
      if (value != null) {
        _entries[key] = (value: value, storedAt: _now());
      }

      return value;
    });
  }

  /// Stores [value], replacing the previous one and restarting its TTL.
  void add(K key, V value) {
    _entries[key] = (value: value, storedAt: _now());
  }

  /// Removes a value that doesn't exist anymore, for agromate a deleted item.
  void remove(K key) {
    _entries.remove(key);
  }

  /// Removes all the values
  void clear() {
    _entries.clear();
  }

  /// Forces the next [get] to fetch the value of [key], or all the values if
  /// [key] is omitted.
  void invalidate([K? key]) {
    if (key == null) {
      clear();
    } else {
      remove(key);
    }
  }

  /// Return the value of [key] if valid in the cache or null if invalid
  V? _peek(K key) {
    final entry = _entries[key];
    if (entry == null) return null;

    if (_now().difference(entry.storedAt) >= ttl) {
      _entries.remove(key);
      return null;
    }

    return entry.value;
  }
}
