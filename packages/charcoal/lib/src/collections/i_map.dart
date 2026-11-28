import 'dart:collection';

import 'package:meta/meta.dart';

/// An immutable map, read and written as a JSON object.
/// Mutations go through [rebuild], which returns a fresh map.
extension type const IMap<K, V>._(Map<K, V> _entries) {
  new(Map<K, V> entries) : this._(Map.of(entries));
  const new empty() : this._(const {});

  V? operator [](Object? key) => _entries[key];
  int get length => _entries.length;
  bool get isEmpty => _entries.isEmpty;
  bool get isNotEmpty => _entries.isNotEmpty;
  Iterable<K> get keys => _entries.keys;
  Iterable<V> get values => _entries.values;
  Iterable<MapEntry<K, V>> get entries => _entries.entries;
  bool containsKey(Object? key) => _entries.containsKey(key);
  bool containsValue(Object? value) => _entries.containsValue(value);
  Map<K, V> asMap() => UnmodifiableMapView(_entries);

  void forEach(void Function(K key, V value) action) {
    _entries.forEach(action);
  }

  @useResult
  IMap<K, V> rebuild(void Function(Map<K, V> map) change) {
    final entries = {..._entries};
    change(entries);
    return IMap._(entries);
  }
}
