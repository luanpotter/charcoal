import 'dart:collection';

import 'package:meta/meta.dart';

/// An immutable set, read and written as a JSON array.
/// Mutations go through [rebuild], which returns a fresh set.
extension type const ISet<E>._(Set<E> _items) implements Iterable<E> {
  new(Iterable<E> items) : this._(Set.of(items));
  const new empty() : this._(const {});

  E? lookup(Object? item) => _items.lookup(item);
  bool containsAll(Iterable<Object?> items) => _items.containsAll(items);
  Set<E> asSet() => UnmodifiableSetView(_items);

  @useResult
  ISet<E> rebuild(void Function(Set<E> set) change) {
    final items = {..._items};
    change(items);
    return ISet._(items);
  }
}
