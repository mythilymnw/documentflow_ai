// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'workflow_model.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

Serializer<WorkflowModel> _$workflowModelSerializer =
    _$WorkflowModelSerializer();

class _$WorkflowModelSerializer implements StructuredSerializer<WorkflowModel> {
  @override
  final Iterable<Type> types = const [WorkflowModel, _$WorkflowModel];
  @override
  final String wireName = 'WorkflowModel';

  @override
  Iterable<Object?> serialize(
    Serializers serializers,
    WorkflowModel object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = <Object?>[
      'step',
      serializers.serialize(object.step, specifiedType: const FullType(int)),
      'description',
      serializers.serialize(
        object.description,
        specifiedType: const FullType(String),
      ),
    ];

    return result;
  }

  @override
  WorkflowModel deserialize(
    Serializers serializers,
    Iterable<Object?> serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = WorkflowModelBuilder();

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

class _$WorkflowModel extends WorkflowModel {
  @override
  final int step;
  @override
  final String description;

  factory _$WorkflowModel([void Function(WorkflowModelBuilder)? updates]) =>
      (WorkflowModelBuilder()..update(updates))._build();

  _$WorkflowModel._({required this.step, required this.description})
    : super._();
  @override
  WorkflowModel rebuild(void Function(WorkflowModelBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  WorkflowModelBuilder toBuilder() => WorkflowModelBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is WorkflowModel &&
        step == other.step &&
        description == other.description;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, step.hashCode);
    _$hash = $jc(_$hash, description.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'WorkflowModel')
          ..add('step', step)
          ..add('description', description))
        .toString();
  }
}

class WorkflowModelBuilder
    implements Builder<WorkflowModel, WorkflowModelBuilder> {
  _$WorkflowModel? _$v;

  int? _step;
  int? get step => _$this._step;
  set step(int? step) => _$this._step = step;

  String? _description;
  String? get description => _$this._description;
  set description(String? description) => _$this._description = description;

  WorkflowModelBuilder();

  WorkflowModelBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _step = $v.step;
      _description = $v.description;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(WorkflowModel other) {
    _$v = other as _$WorkflowModel;
  }

  @override
  void update(void Function(WorkflowModelBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  WorkflowModel build() => _build();

  _$WorkflowModel _build() {
    final _$result =
        _$v ??
        _$WorkflowModel._(
          step: BuiltValueNullFieldError.checkNotNull(
            step,
            r'WorkflowModel',
            'step',
          ),
          description: BuiltValueNullFieldError.checkNotNull(
            description,
            r'WorkflowModel',
            'description',
          ),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
