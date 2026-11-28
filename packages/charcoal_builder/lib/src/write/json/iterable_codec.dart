import 'package:charcoal_builder/src/model/field_type.dart';
import 'package:charcoal_builder/src/write/json/field_codec.dart';
import 'package:charcoal_builder/src/write/json/iteration.dart';
import 'package:charcoal_builder/src/write/json/statements.dart';

/// A JSON array, using the fastest code its [IterableKind] allows.
final class IterableCodec(this._type) extends FieldCodec {
  final IterableFieldType _type;

  FieldCodec get _element => FieldCodec.of(_type.element);
  bool get _isList => _type.kind == IterableKind.list;
  bool get _isSet => _type.kind == IterableKind.set;

  String get _coreName {
    return switch (_type.kind) {
      IterableKind.list => 'List',
      IterableKind.set => 'Set',
      IterableKind.other => 'Iterable',
    };
  }

  @override
  String get typeName {
    final immutable = _type.isImmutable ? (_isSet ? 'ISet' : 'IList') : null;
    final name = immutable ?? _type.ofClass ?? _coreName;
    return '$name<${_element.typeName}>';
  }

  /// Builds the declared collection out of a new [collection].
  ///
  /// An `ISet` takes it as it is, as nothing else holds it, but an `IList`
  /// makes it unmodifiable.
  String built(String collection) {
    if (!_type.isImmutable) {
      return Iteration.built(_type.ofClass, collection);
    }
    final held = _isSet
        ? collection
        : 'List<${_element.typeName}>.unmodifiable($collection)';
    return '($held as $typeName)';
  }

  @override
  bool get isPassthrough => _isList && _element.isPassthrough;

  @override
  String convert(String value, int depth) {
    final item = '\$e$depth';
    return '[for (final $item in $value) '
        '${_element.encode(item, depth + 1)}]';
  }

  @override
  String decode(String value, int depth) {
    final item = '\$e$depth';
    final loop =
        'for (final $item in $value as List<Object?>) '
        '${_element.decode(item, depth + 1)}';
    return built(_isSet ? '{$loop}' : '[$loop]');
  }

  @override
  void read(StringBuffer out, String target, int depth) {
    final collection = '\$c$depth';
    final item = '\$e$depth';
    final elementType = _element.typeName;
    out
      ..writeln('final $collection = <$elementType>${_isSet ? '{}' : '[]'};')
      ..writeln(r'if ($r.enterArray()) {')
      ..writeln('do {')
      ..writeln('final $elementType $item;');
    _element.read(out, item, depth + 1);
    out
      ..writeln('$collection.add($item);')
      ..writeln(r'} while ($r.nextInArray());')
      ..writeln('}')
      ..writeln('$target = ${built(collection)};');
  }

  @override
  void write(Statements out, String value, int depth) {
    out.literal('[');
    if (_isList) {
      _writeWithIndex(out, value, depth);
    } else {
      Iteration.open(out, value, depth);
      _element.write(out, '\$e$depth', depth + 1);
      Iteration.close(out);
    }
    out.literal(']');
  }

  void _writeWithIndex(Statements out, String value, int depth) {
    final index = '\$i$depth';
    out
      ..code('for (var $index = 0; $index < $value.length; $index++) {')
      ..code("if ($index > 0) \$sink.write(',');");
    _element.write(out, '$value[$index]', depth + 1);
    out.code('}');
  }
}
