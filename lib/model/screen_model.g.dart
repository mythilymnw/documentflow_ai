// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'screen_model.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

Serializer<ScreenModel> _$screenModelSerializer = _$ScreenModelSerializer();

class _$ScreenModelSerializer implements StructuredSerializer<ScreenModel> {
  @override
  final Iterable<Type> types = const [ScreenModel, _$ScreenModel];
  @override
  final String wireName = 'ScreenModel';

  @override
  Iterable<Object?> serialize(
    Serializers serializers,
    ScreenModel object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = <Object?>[
      'screenName',
      serializers.serialize(
        object.screenName,
        specifiedType: const FullType(String),
      ),
    ];

    return result;
  }

  @override
  ScreenModel deserialize(
    Serializers serializers,
    Iterable<Object?> serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = ScreenModelBuilder();

    final iterator = serialized.iterator;
    while (iterator.moveNext()) {
      final key = iterator.current! as String;
      iterator.moveNext();
      final Object? value = iterator.current;
      switch (key) {
        case 'screenName':
          result.screenName =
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

class _$ScreenModel extends ScreenModel {
  @override
  final String screenName;

  factory _$ScreenModel([void Function(ScreenModelBuilder)? updates]) =>
      (ScreenModelBuilder()..update(updates))._build();

  _$ScreenModel._({required this.screenName}) : super._();
  @override
  ScreenModel rebuild(void Function(ScreenModelBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  ScreenModelBuilder toBuilder() => ScreenModelBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is ScreenModel && screenName == other.screenName;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, screenName.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(
      r'ScreenModel',
    )..add('screenName', screenName)).toString();
  }
}

class ScreenModelBuilder implements Builder<ScreenModel, ScreenModelBuilder> {
  _$ScreenModel? _$v;

  String? _screenName;
  String? get screenName => _$this._screenName;
  set screenName(String? screenName) => _$this._screenName = screenName;

  ScreenModelBuilder();

  ScreenModelBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _screenName = $v.screenName;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(ScreenModel other) {
    _$v = other as _$ScreenModel;
  }

  @override
  void update(void Function(ScreenModelBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  ScreenModel build() => _build();

  _$ScreenModel _build() {
    final _$result =
        _$v ??
        _$ScreenModel._(
          screenName: BuiltValueNullFieldError.checkNotNull(
            screenName,
            r'ScreenModel',
            'screenName',
          ),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
