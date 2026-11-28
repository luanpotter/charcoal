import 'package:charcoal/collections.dart';
import 'package:test/test.dart';

void main() {
  group('IList', () {
    test('copies what it is given, and throws on a write through a cast', () {
      final source = ['a', 'b'];
      final list = IList(source);
      source.add('c');

      expect(list, ['a', 'b']);
      expect(() => (list as List<String>).add('c'), throwsUnsupportedError);
      expect(() => list.asList()[0] = 'z', throwsUnsupportedError);
    });

    test('rebuilds into a new list, leaving itself as it was', () {
      final list = IList(['a', 'b', 'c']);
      List<String>? kept;
      final rebuilt = list.rebuild((list) {
        kept = list;
        list
          ..add('d')
          ..remove('a');
      });
      kept!.add('e');

      expect(rebuilt, ['b', 'c', 'd']);
      expect(list, ['a', 'b', 'c']);
      expect(() => (rebuilt as List<String>).add('e'), throwsUnsupportedError);
    });

    test('reads like a list', () {
      final list = IList(['a', 'b', 'a']);

      expect(list[1], 'b');
      expect(list.length, 3);
      expect(list.indexOf('a'), 0);
      expect(list.lastIndexOf('a'), 2);
      expect(list.reversed, ['a', 'b', 'a']);
      expect(list.sublist(1), ['b', 'a']);
      expect(const IList<int>.empty(), isEmpty);
    });
  });

  group('ISet', () {
    test('copies what it is given, and shows itself as unmodifiable', () {
      final source = {'a'};
      final set = ISet(source);
      source.add('b');

      expect(set, {'a'});
      expect(() => set.asSet().add('b'), throwsUnsupportedError);
    });

    test('rebuilds into a new set, leaving itself as it was', () {
      final set = ISet({'a', 'b'});
      final rebuilt = set.rebuild(
        (set) => set
          ..add('c')
          ..remove('a'),
      );

      expect(rebuilt, {'b', 'c'});
      expect(set, {'a', 'b'});
    });

    test('reads like a set', () {
      final set = ISet({'a', 'b'});

      expect(set.contains('a'), isTrue);
      expect(set.containsAll(['a', 'b']), isTrue);
      expect(set.lookup('a'), 'a');
      expect(const ISet<int>.empty(), isEmpty);
    });
  });

  group('IMap', () {
    test('copies what it is given, and shows itself as unmodifiable', () {
      final source = {'a': 1};
      final map = IMap(source);
      source['b'] = 2;

      expect(map.asMap(), {'a': 1});
      expect(() => map.asMap()['b'] = 2, throwsUnsupportedError);
    });

    test('rebuilds into a new map, leaving itself as it was', () {
      final map = IMap({'a': 1, 'b': 2});
      final rebuilt = map.rebuild(
        (map) => map
          ..['c'] = 3
          ..remove('a'),
      );

      expect(rebuilt.asMap(), {'b': 2, 'c': 3});
      expect(map.asMap(), {'a': 1, 'b': 2});
    });

    test('reads like a map', () {
      final map = IMap({'a': 1});

      expect(map['a'], 1);
      expect(map['z'], isNull);
      expect(map.length, 1);
      expect(map.isNotEmpty, isTrue);
      expect(map.keys, ['a']);
      expect(map.values, [1]);
      expect(map.containsKey('a'), isTrue);
      expect(map.containsValue(1), isTrue);
      expect(const IMap<String, int>.empty().isEmpty, isTrue);
    });
  });
}
