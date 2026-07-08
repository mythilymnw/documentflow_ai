// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'user_guidance_model.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

Serializer<UserGuidanceModel> _$userGuidanceModelSerializer =
    _$UserGuidanceModelSerializer();

class _$UserGuidanceModelSerializer
    implements StructuredSerializer<UserGuidanceModel> {
  @override
  final Iterable<Type> types = const [UserGuidanceModel, _$UserGuidanceModel];
  @override
  final String wireName = 'UserGuidanceModel';

  @override
  Iterable<Object?> serialize(
    Serializers serializers,
    UserGuidanceModel object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = <Object?>[
      'step',
      serializers.serialize(object.step, specifiedType: const FullType(int)),
      'title',
      serializers.serialize(
        object.title,
        specifiedType: const FullType(String),
      ),
      'instruction',
      serializers.serialize(
        object.instruction,
        specifiedType: const FullType(String),
      ),
      'expectedResult',
      serializers.serialize(
        object.expectedResult,
        specifiedType: const FullType(String),
      ),
    ];

    return result;
  }

  @override
  UserGuidanceModel deserialize(
    Serializers serializers,
    Iterable<Object?> serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = UserGuidanceModelBuilder();

    final iterator = serialized.iterator;
    while (iterator.moveNext()) {
      final key = iterator.current! as String;
      iterator.moveNext();
      final Object? value = iterator.current;
      switch (key) {
        case 'step':
          result.step =
              serializers.deserialize(
                    value,
                    specifiedType: const FullType(int),
                  )!
                  as int;
          break;
        case 'title':
          result.title =
              serializers.deserialize(
                    value,
                    specifiedType: const FullType(String),
                  )!
                  as String;
          break;
        case 'instruction':
          result.instruction =
              serializers.deserialize(
                    value,
                    specifiedType: const FullType(String),
                  )!
                  as String;
          break;
        case 'expectedResult':
          result.expectedResult =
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

class _$UserGuidanceModel extends UserGuidanceModel {
  @override
  final int step;
  @override
  final String title;
  @override
  final String instruction;
  @override
  final String expectedResult;

  factory _$UserGuidanceModel([
    void Function(UserGuidanceModelBuilder)? updates,
  ]) => (UserGuidanceModelBuilder()..update(updates))._build();

  _$UserGuidanceModel._({
    required this.step,
    required this.title,
    required this.instruction,
    required this.expectedResult,
  }) : super._();
  @override
  UserGuidanceModel rebuild(void Function(UserGuidanceModelBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  UserGuidanceModelBuilder toBuilder() =>
      UserGuidanceModelBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is UserGuidanceModel &&
        step == other.step &&
        title == other.title &&
        instruction == other.instruction &&
        expectedResult == other.expectedResult;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, step.hashCode);
    _$hash = $jc(_$hash, title.hashCode);
    _$hash = $jc(_$hash, instruction.hashCode);
    _$hash = $jc(_$hash, expectedResult.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'UserGuidanceModel')
          ..add('step', step)
          ..add('title', title)
          ..add('instruction', instruction)
          ..add('expectedResult', expectedResult))
        .toString();
  }
}

class UserGuidanceModelBuilder
    implements Builder<UserGuidanceModel, UserGuidanceModelBuilder> {
  _$UserGuidanceModel? _$v;

  int? _step;
  int? get step => _$this._step;
  set step(int? step) => _$this._step = step;

  String? _title;
  String? get title => _$this._title;
  set title(String? title) => _$this._title = title;

  String? _instruction;
  String? get instruction => _$this._instruction;
  set instruction(String? instruction) => _$this._instruction = instruction;

  String? _expectedResult;
  String? get expectedResult => _$this._expectedResult;
  set expectedResult(String? expectedResult) =>
      _$this._expectedResult = expectedResult;

  UserGuidanceModelBuilder();

  UserGuidanceModelBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _step = $v.step;
      _title = $v.title;
      _instruction = $v.instruction;
      _expectedResult = $v.expectedResult;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(UserGuidanceModel other) {
    _$v = other as _$UserGuidanceModel;
  }

  @override
  void update(void Function(UserGuidanceModelBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  UserGuidanceModel build() => _build();

  _$UserGuidanceModel _build() {
    final _$result =
        _$v ??
        _$UserGuidanceModel._(
          step: BuiltValueNullFieldError.checkNotNull(
            step,
            r'UserGuidanceModel',
            'step',
          ),
          title: BuiltValueNullFieldError.checkNotNull(
            title,
            r'UserGuidanceModel',
            'title',
          ),
          instruction: BuiltValueNullFieldError.checkNotNull(
            instruction,
            r'UserGuidanceModel',
            'instruction',
          ),
          expectedResult: BuiltValueNullFieldError.checkNotNull(
            expectedResult,
            r'UserGuidanceModel',
            'expectedResult',
          ),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
