import 'dart:convert';

import 'package:charcoal/collections.dart';
import 'package:charcoal_example/author.dart';
import 'package:charcoal_example/genre.dart';
import 'package:charcoal_example/language.dart';
import 'package:charcoal_example/reading_list.dart';
import 'package:test/test.dart';

const _herbert = Author(penName: null, name: 'Frank Herbert');
const _le = Author(penName: null, name: 'Ursula K. Le Guin');

ReadingList _list() {
  return ReadingList(
    name: 'Desert',
    authors: IList([_herbert, _le]),
    genres: ISet({Genre.sciFi, Genre.fantasy}),
    titles: IMap({Language.portuguese: 'Duna'}),
    chapters: IList([
      IList(['Dune', 'Desert']),
      const IList.empty(),
    ]),
  );
}

void main() {
  test('writes plain JSON arrays and objects', () {
    final list = _list();

    const authors = '[{"name":"Frank Herbert"},{"name":"Ursula K. Le Guin"}]';
    expect(
      list.toJsonString(),
      '{"name":"Desert","authors":$authors,"genres":["sciFi","fantasy"],'
      '"titles":{"portuguese":"Duna"},"chapters":[["Dune","Desert"],[]]}',
    );
    expect(list.toJsonString(), jsonEncode(list.toMap()));
  });

  test('round trips through a string and a map, comparing by content', () {
    final list = _list();

    expect(ReadingListCharcoal.fromJsonString(list.toJsonString()), list);
    expect(ReadingListCharcoal.fromMap(list.toMap()), list);
    expect(list.hashCode, _list().hashCode);
    expect(list, isNot(list.copyWith(genres: ISet({Genre.sciFi}))));
  });

  test('decodes lists that throw on a write, even through a cast', () {
    for (final decoded in [
      ReadingListCharcoal.fromJsonString(_list().toJsonString()),
      ReadingListCharcoal.fromMap(_list().toMap()),
    ]) {
      expect(
        () => (decoded.authors as List<Author>).add(_le),
        throwsUnsupportedError,
      );
      expect(
        () => (decoded.chapters.first as List<String>).add('Dune'),
        throwsUnsupportedError,
      );
    }
  });

  test('hands toMap a map of its own', () {
    final list = _list();
    (list.toMap()['titles']! as Map<String, Object?>)['english'] = 'Dune';

    expect(list.titles.length, 1);
  });

  test('takes empty defaults for missing keys', () {
    final list = ReadingListCharcoal.fromJsonString(
      '{"name":"Empty","authors":[]}',
    );

    expect(list.genres, isEmpty);
    expect(list.titles.isEmpty, isTrue);
    expect(list.chapters, isEmpty);
    expect(list, const ReadingList(name: 'Empty', authors: IList.empty()));
  });

  test('a copy shares what holds values, and rebuilds the rest', () {
    final shelf = Shelf(
      label: 'Nightstand',
      tags: IList(['unread']),
      bookmarks: IList([Bookmark(page: 12)]),
    );
    final copy = shelf.copy();
    copy.bookmarks.first.page = 40;

    expect(identical(copy.tags, shelf.tags), isTrue);
    expect(identical(copy.bookmarks, shelf.bookmarks), isFalse);
    expect(shelf.bookmarks.first.page, 12);
    expect(
      () => (copy.bookmarks as List<Bookmark>).add(Bookmark(page: 1)),
      throwsUnsupportedError,
    );
  });
}
