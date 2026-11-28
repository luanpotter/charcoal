import 'package:charcoal/charcoal.dart';
import 'package:charcoal/collections.dart';
import 'package:charcoal_example/author.dart';
import 'package:charcoal_example/genre.dart';
import 'package:charcoal_example/language.dart';

part 'reading_list.charcoal.g.dart';

@immutable
@Charcoal()
final class const ReadingList({
  required this.name,
  required this.authors,
  this.genres = const ISet.empty(),
  this.titles = const IMap.empty(),
  this.chapters = const IList.empty(),
}) with ReadingListCharcoal {
  final String name;
  final IList<Author> authors;
  final ISet<Genre> genres;
  final IMap<Language, String> titles;
  final IList<IList<String>> chapters;
}

@Charcoal()
final class Bookmark({required this.page}) with BookmarkCharcoal {
  int page;
}

@Charcoal()
final class Shelf({
  required this.label,
  required this.tags,
  required this.bookmarks,
}) with ShelfCharcoal {
  String label;
  final IList<String> tags;
  final IList<Bookmark> bookmarks;
}
