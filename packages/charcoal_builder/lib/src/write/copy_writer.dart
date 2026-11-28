import 'package:charcoal_builder/src/model/class_model.dart';
import 'package:charcoal_builder/src/model/field_type.dart';
import 'package:charcoal_builder/src/write/code.dart';
import 'package:charcoal_builder/src/write/json/field_codec.dart';
import 'package:charcoal_builder/src/write/json/iterable_codec.dart';
import 'package:charcoal_builder/src/write/json/map_codec.dart';

/// Writes `copy` and `copyWith`, which share only what is a value.
abstract final class CopyWriter() {
  static const _keep = r'_$keep';
  static const _source = r'_$it';

  /// What marks a `copyWith` parameter as left out, once per part.
  static final String sentinel = code('''
    const Object $_keep = _\$Keep();

    final class const _\$Keep();
    ''');

  static bool needsSentinel(Iterable<ClassModel> classes) {
    return classes.any((model) => model.fields.any(_needsSentinel));
  }

  static String members(ClassModel model) {
    final name = model.name;
    final copy = _copy(model);
    if (model.handWritten.contains('copyWith')) {
      return copy;
    }
    // Telling `x: null` from leaving `x` out takes a sentinel default, and so a
    // wider parameter type. The getter gives callers the exact field types. It
    // returns a closure, as a tear-off of a method would be a second call.
    final construct = _construct(model, (field) => _replaced(model, field));
    if (model.fields.isEmpty) {
      return code('''
        $copy

        $name Function() get copyWith => () => $construct;
        ''');
    }
    return code('''
      $copy

      $name Function(${_parameters(model.fields, _publicParameter)}) get copyWith {
        final $_source = this as $name;
        return (${_parameters(model.fields, _privateParameter)}) =>
            $construct;
      }
      ''');
  }

  static String _copy(ClassModel model) {
    final name = model.name;
    if (model.handWritten.contains('copy')) {
      return copyStatic(model);
    }
    if (model.isImmutable) {
      return '$name copy() => this as $name;';
    }
    return code('''
      $name copy() => \$copy(this as $name);

      ${copyStatic(model)}
      ''');
  }

  /// What a holder calls, going through a hand-written `copy` if there is one.
  static String copyStatic(ClassModel model) {
    if (model.isImmutable) {
      return '';
    }
    final name = model.name;
    final signature =
        'static $name \$copy${model.typeParameters}($name \$it) =>';
    if (model.handWritten.contains('copy')) {
      return '$signature \$it.copy();';
    }
    final constructed = _construct(
      model,
      (field) => _copyOf(field.type, '\$it.${field.name}', 0),
    );
    return '$signature $constructed;';
  }

  static String _construct(
    ClassModel model,
    String Function(FieldModel field) valueOf,
  ) {
    final arguments = model.fields
        .map((field) {
          final value = valueOf(field);
          return field.isNamedParameter ? '${field.name}: $value' : value;
        })
        .join(', ');
    return '${model.constructor}($arguments)';
  }

  static String _parameters(
    List<FieldModel> fields,
    String Function(FieldModel field) parameterOf,
  ) {
    return fields.isEmpty ? '' : '{${fields.map(parameterOf).join(', ')}}';
  }

  static String _publicParameter(FieldModel field) {
    return '${FieldCodec.of(field.type).typeName} ${field.name}';
  }

  /// Only what can be null needs a sentinel: elsewhere, null means left out.
  static String _privateParameter(FieldModel field) {
    return _needsSentinel(field)
        ? 'Object? ${field.name} = $_keep'
        : '${FieldCodec.of(field.type).typeName}? ${field.name}';
  }

  static String _replaced(ClassModel model, FieldModel field) {
    final name = field.name;
    final current = '$_source.$name';
    final kept = model.isImmutable ? current : _copyOf(field.type, current, 0);
    return _needsSentinel(field)
        ? '$name is _\$Keep ? $kept : '
              '$name as ${FieldCodec.of(field.type).typeName}'
        : '$name ?? $kept';
  }

  /// A type parameter counts, as it could turn out to be nullable.
  static bool _needsSentinel(FieldModel field) {
    return field.type is NullableFieldType ||
        field.type is TypeParameterFieldType;
  }

  /// An expression building anew whatever a later write to [value] could reach.
  static String _copyOf(FieldType type, String value, int depth) {
    return switch (type) {
      PrimitiveFieldType() ||
      EnumFieldType() ||
      AdapterFieldType() ||
      TypeParameterFieldType() => value,
      ClassFieldType(:final isImmutable, :final owner) =>
        isImmutable ? value : '$owner.\$copy($value)',
      final ExtensionFieldType type =>
        type.isValue ? value : _copyExtension(type, value, depth),
      final NullableFieldType type =>
        type.isValue ? value : _copyNullable(type, value, depth),
      final IterableFieldType type => _copyIterable(type, value, depth),
      final MapFieldType type => _copyMap(type, value, depth),
    };
  }

  static String _copyExtension(
    ExtensionFieldType type,
    String value,
    int depth,
  ) {
    final representation = type.representation;
    final cast = FieldCodec.of(representation).typeName;
    final copied = _copyOf(representation, '($value as $cast)', depth);
    return '($copied) as ${type.typeName}';
  }

  static String _copyNullable(
    NullableFieldType type,
    String value,
    int depth,
  ) {
    final present = '\$v$depth';
    final copied = _copyOf(type.inner, present, depth + 1);
    return 'switch ($value) { null => null, final $present => $copied }';
  }

  static String _copyIterable(
    IterableFieldType type,
    String value,
    int depth,
  ) {
    final element = FieldCodec.of(type.element).typeName;
    final item = '\$e$depth';
    final copied = _copyOf(type.element, item, depth + 1);
    if (type.isImmutable) {
      if (type.element.isValue) {
        return value;
      }
      final items = 'for (final $item in $value) $copied';
      final collection = type.kind == IterableKind.set
          ? '<$element>{$items}'
          : '<$element>[$items]';
      return IterableCodec(type).built(collection);
    }
    final items = type.element.isValue
        ? '...$value'
        : 'for (final $item in $value) $copied';
    if (type.ofClass case final ofClass?) {
      final source = type.element.isValue ? value : '<$element>[$items]';
      return '$ofClass<$element>.of($source)';
    }
    return type.kind == IterableKind.set
        ? '<$element>{$items}'
        : '<$element>[$items]';
  }

  static String _copyMap(MapFieldType type, String value, int depth) {
    final arguments =
        '${FieldCodec.of(type.key).typeName}, '
        '${FieldCodec.of(type.value).typeName}';
    final entry = '\$e$depth';
    if (type.isImmutable) {
      if (type.value.isValue) {
        return value;
      }
      final copied = _copyOf(type.value, '$entry.value', depth + 1);
      return MapCodec(type).built(
        '<$arguments>{for (final $entry in $value.entries) '
        '$entry.key: $copied}',
      );
    }
    final entries = type.value.isValue
        ? '...$value'
        : 'for (final $entry in $value.entries) '
              '$entry.key: ${_copyOf(type.value, '$entry.value', depth + 1)}';
    if (type.ofClass case final ofClass?) {
      final source = type.value.isValue ? value : '<$arguments>{$entries}';
      return '$ofClass<$arguments>.of($source)';
    }
    return '<$arguments>{$entries}';
  }
}
