import 'package:meta/meta.dart';

/// An immutable list, read and written as a JSON array.
/// Mutations go through [rebuild], which returns a fresh list.
extension type const IList<E>._(List<E> _items) implements Iterable<E> {
  new(Iterable<E> items) : this._(List.unmodifiable(items));
  const new empty() : this._(const []);

  E operator [](int index) => _items[index];
  int indexOf(E item, [int start = 0]) => _items.indexOf(item, start);
  int lastIndexOf(E item, [int? start]) => _items.lastIndexOf(item, start);
  Iterable<E> get reversed => _items.reversed;
  List<E> asList() => _items;

  IList<E> sublist(int start, [int? end]) {
    return IList(_items.getRange(start, end ?? _items.length));
  }

  @useResult
  IList<E> rebuild(void Function(List<E> list) change) {
    final items = [..._items];
    change(items);
    return IList(items);
  }
}
