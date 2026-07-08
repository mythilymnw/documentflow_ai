// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'feature_model.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

Serializer<FeatureModel> _$featureModelSerializer = _$FeatureModelSerializer();

class _$FeatureModelSerializer implements StructuredSerializer<FeatureModel> {
  @override
  final Iterable<Type> types = const [FeatureModel, _$FeatureModel];
  @override
  final String wireName = 'FeatureModel';

  @override
  Iterable<Object?> serialize(
    Serializers serializers,
    FeatureModel object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = <Object?>[
      'featureName',
      serializers.serialize(
        object.featureName,
        specifiedType: const FullType(String),
      ),
      'description',
      serializers.serialize(
        object.description,
        specifiedType: const FullType(String),
      ),
    ];

    return result;
  }

  @override
  FeatureModel deserialize(
    Serializers serializers,
    Iterable<Object?> serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = FeatureModelBuilder();

    final iterator = serialized.iterator;
    while (iterator.moveNext()) {
      final key = iterator.current! as String;
      iterator.moveNext();
      final Object? value = iterator.current;
      switch (key) {
        case 'featureName':
          result.featureName =
              serializers.deserialize(
                    value,
                    specifiedType: const FullType(String),
                  )!
                  as String;
          break;
        case 'description':
          result.description =
              serializers.deserialize(
                    value,
                    specifiedType: const FullType(String),
                  )!
                  as String;
          break;
      }
    }

    return result.build();
  }
}

class _$FeatureModel extends FeatureModel {
  @override
  final String featureName;
  @override
  final String description;

  factory _$FeatureModel([void Function(FeatureModelBuilder)? updates]) =>
      (FeatureModelBuilder()..update(updates))._build();

  _$FeatureModel._({required this.featureName, required this.description})
    : super._();
  @override
  FeatureModel rebuild(void Function(FeatureModelBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  FeatureModelBuilder toBuilder() => FeatureModelBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is FeatureModel &&
        featureName == other.featureName &&
        description == other.description;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, featureName.hashCode);
    _$hash = $jc(_$hash, description.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'FeatureModel')
          ..add('featureName', featureName)
          ..add('description', description))
        .toString();
  }
}

class FeatureModelBuilder
    implements Builder<FeatureModel, FeatureModelBuilder> {
  _$FeatureModel? _$v;

  String? _featureName;
  String? get featureName => _$this._featureName;
  set featureName(String? featureName) => _$this._featureName = featureName;

  String? _description;
  String? get description => _$this._description;
  set description(String? description) => _$this._description = description;

  FeatureModelBuilder();

  FeatureModelBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _featureName = $v.featureName;
      _description = $v.description;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(FeatureModel other) {
    _$v = other as _$FeatureModel;
  }

  @override
  void update(void Function(FeatureModelBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  FeatureModel build() => _build();

  _$FeatureModel _build() {
    final _$result =
        _$v ??
        _$FeatureModel._(
          featureName: BuiltValueNullFieldError.checkNotNull(
            featureName,
            r'FeatureModel',
            'featureName',
          ),
          description: BuiltValueNullFieldError.checkNotNull(
            description,
            r'FeatureModel',
            'description',
          ),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
