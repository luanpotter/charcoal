import 'package:build_test/build_test.dart';
import 'package:test/test.dart';

import 'support.dart';

const String _collections = "import 'package:charcoal/collections.dart';";

void main() {
  group('immutable collections', () {
    test(
      'read and write as JSON, making a decoded IList unmodifiable',
      () async {
        final result = await build(
          '''
        $_collections
        $header
        @Charcoal()
        final class Book(this.tags, this.genres, this.ratings) with BookCharcoal {
          final IList<String> tags;
          final ISet<String> genres;
          final IMap<String, int> ratings;
        }
        ''',
          outputs: {
            output: decodedMatches(
              allOf([
                contains(r"'tags': $it.tags,"),
                contains(r"'genres': [for (final $e0 in $it.genres) $e0]"),
                contains(r"'ratings': {for (final $e0 in $it.ratings.entries)"),
                contains(
                  r"List<String>.unmodifiable([for (final $e0 in $json['tags']",
                ),
                contains('as IList<String>'),
                contains(r'List<String>.unmodifiable($c0) as IList<String>'),
                contains(r'$c0 as ISet<String>'),
                contains(r'$c0 as IMap<String, int>'),
                contains(r'for (var $i0 = 0; $i0 < $it.tags.length; $i0++)'),
              ]),
            ),
          },
        );

        expect(result.succeeded, isTrue);
      },
    );

    test('nest, at each depth', () async {
      final result = await build(
        '''
        $_collections
        $header
        @Charcoal()
        final class Book(this.shelves, this.byShelf) with BookCharcoal {
          final IList<IList<int>> shelves;
          final IMap<String, ISet<String>> byShelf;
        }
        ''',
        outputs: {
          output: decodedMatches(
            allOf([
              contains('List<IList<int>>.unmodifiable(['),
              contains('List<int>.unmodifiable(['),
              contains('as IMap<String, ISet<String>>'),
            ]),
          ),
        },
      );

      expect(result.succeeded, isTrue);
    });

    test('share in a copy what holds values, and rebuild the rest', () async {
      final result = await build(
        '''
        $_collections
        $header
        @Charcoal()
        final class Shelf(this.label) with ShelfCharcoal {
          String label;
        }
        @Charcoal()
        final class Book(this.tags, this.ratings, this.shelves, this.byName) with BookCharcoal {
          final IList<String> tags;
          final IMap<String, int> ratings;
          final IList<Shelf> shelves;
          final IMap<String, Shelf> byName;
        }
        ''',
        outputs: {
          output: decodedMatches(
            allOf([
              contains('Book(\n    \$it.tags,\n    \$it.ratings,\n'),
              contains(
                r'List<Shelf>.unmodifiable(<Shelf>[for (final $e0 in '
                r'$it.shelves) ShelfCharcoal.$copy($e0)])',
              ),
              contains('as IList<Shelf>'),
              contains(
                r'<String, Shelf>{for (final $e0 in $it.byName.entries) '
                r'$e0.key: ShelfCharcoal.$copy($e0.value)}',
              ),
              contains('as IMap<String, Shelf>'),
            ]),
          ),
        },
      );

      expect(result.succeeded, isTrue);
    });

    test('compare by content in a @immutable class', () async {
      final result = await build(
        '''
        $_collections
        $header
        @immutable
        @Charcoal()
        final class Book(this.tags, this.genres, this.ratings) with BookCharcoal {
          final IList<String> tags;
          final ISet<String> genres;
          final IMap<String, int> ratings;
        }
        ''',
        outputs: {
          output: decodedMatches(
            allOf([
              contains(r'if ($a.tags.length != $b.tags.length) return false;'),
              contains(r'if (!$b.genres.contains($e0)) return false;'),
              contains(r'if (!$b.ratings.containsKey($e0.key)) return false;'),
            ]),
          ),
        },
      );

      expect(result.succeeded, isTrue);
    });

    test('take empty constant defaults under Omit.empty', () async {
      final result = await build(
        '''
        $_collections
        $header
        @Charcoal(omit: Omit.empty)
        final class const Book({
          this.tags = const IList.empty(),
          this.genres = const ISet.empty(),
          this.ratings = const IMap.empty(),
        }) with BookCharcoal {
          final IList<String> tags;
          final ISet<String> genres;
          final IMap<String, int> ratings;
        }
        ''',
        outputs: {
          output: decodedMatches(
            allOf([
              contains(r'if ($it.tags.isNotEmpty)'),
              contains(r'if ($it.ratings.isNotEmpty)'),
              contains('bool get isEmpty'),
            ]),
          ),
        },
      );

      expect(result.succeeded, isTrue);
    });

    test('fail the build on a mutable class inside a @immutable one', () async {
      await expectBuildError(
        '''
        $_collections
        $header
        @Charcoal()
        final class Shelf(this.label) with ShelfCharcoal {
          String label;
        }
        @immutable
        @Charcoal()
        final class Book(this.shelves) with BookCharcoal {
          final IList<Shelf> shelves;
        }
        ''',
        'Book.shelves holds a Shelf, which is not @immutable',
      );
    });

    test(
      'fail the build on an ISet of what does not compare by value',
      () async {
        await expectBuildError(
          '''
        $_collections
        $header
        @Charcoal()
        final class Shelf(this.label) with ShelfCharcoal {
          String label;
        }
        @Charcoal()
        final class Book(this.shelves) with BookCharcoal {
          final ISet<Shelf> shelves;
        }
        ''',
          'Book.shelves has a Set of values that do not compare by value',
        );
      },
    );

    test('fail the build when imported with a prefix', () async {
      await expectBuildError(
        '''
        import 'package:charcoal/collections.dart' as c;
        $header
        @Charcoal()
        final class Book(this.tags) with BookCharcoal {
          final c.IList<String> tags;
        }
        ''',
        'An IList needs package:charcoal/collections.dart imported',
      );
    });
  });
}
