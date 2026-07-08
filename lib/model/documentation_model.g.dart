// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'documentation_model.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

Serializer<DocumentationModel> _$documentationModelSerializer =
    _$DocumentationModelSerializer();

class _$DocumentationModelSerializer
    implements StructuredSerializer<DocumentationModel> {
  @override
  final Iterable<Type> types = const [DocumentationModel, _$DocumentationModel];
  @override
  final String wireName = 'DocumentationModel';

  @override
  Iterable<Object?> serialize(
    Serializers serializers,
    DocumentationModel object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = <Object?>[
      'applicationName',
      serializers.serialize(
        object.applicationName,
        specifiedType: const FullType(String),
      ),
      'screens',
      serializers.serialize(
        object.screens,
        specifiedType: const FullType(BuiltList, const [
          const FullType(ScreenModel),
        ]),
      ),
      'workflow',
      serializers.serialize(
        object.workflow,
        specifiedType: const FullType(BuiltList, const [
          const FullType(WorkflowModel),
        ]),
      ),
      'features',
      serializers.serialize(
        object.features,
        specifiedType: const FullType(BuiltList, const [
          const FullType(FeatureModel),
        ]),
      ),
      'userGuidance',
      serializers.serialize(
        object.userGuidance,
        specifiedType: const FullType(BuiltList, const [
          const FullType(UserGuidanceModel),
        ]),
      ),
    ];

    return result;
  }

  @override
  DocumentationModel deserialize(
    Serializers serializers,
    Iterable<Object?> serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = DocumentationModelBuilder();

    final iterator = serialized.iterator;
    while (iterator.moveNext()) {
      final key = iterator.current! as String;
      iterator.moveNext();
      final Object? value = iterator.current;
      switch (key) {
        case 'applicationName':
          result.applicationName =
              serializers.deserialize(
                    value,
                    specifiedType: const FullType(String),
                  )!
                  as String;
          break;
        case 'screens':
          result.screens.replace(
            serializers.deserialize(
                  value,
                  specifiedType: const FullType(BuiltList, const [
                    const FullType(ScreenModel),
                  ]),
                )!
                as BuiltList<Object?>,
          );
          break;
        case 'workflow':
          result.workflow.replace(
            serializers.deserialize(
                  value,
                  specifiedType: const FullType(BuiltList, const [
                    const FullType(WorkflowModel),
                  ]),
                )!
                as BuiltList<Object?>,
          );
          break;
        case 'features':
          result.features.replace(
            serializers.deserialize(
                  value,
                  specifiedType: const FullType(BuiltList, const [
                    const FullType(FeatureModel),
                  ]),
                )!
                as BuiltList<Object?>,
          );
          break;
        case 'userGuidance':
          result.userGuidance.replace(
            serializers.deserialize(
                  value,
                  specifiedType: const FullType(BuiltList, const [
                    const FullType(UserGuidanceModel),
                  ]),
                )!
                as BuiltList<Object?>,
          );
          break;
      }
    }

    return result.build();
  }
}

class _$DocumentationModel extends DocumentationModel {
  @override
  final String applicationName;
  @override
  final BuiltList<ScreenModel> screens;
  @override
  final BuiltList<WorkflowModel> workflow;
  @override
  final BuiltList<FeatureModel> features;
  @override
  final BuiltList<UserGuidanceModel> userGuidance;

  factory _$DocumentationModel([
    void Function(DocumentationModelBuilder)? updates,
  ]) => (DocumentationModelBuilder()..update(updates))._build();

  _$DocumentationModel._({
    required this.applicationName,
    required this.screens,
    required this.workflow,
    required this.features,
    required this.userGuidance,
  }) : super._();
  @override
  DocumentationModel rebuild(
    void Function(DocumentationModelBuilder) updates,
  ) => (toBuilder()..update(updates)).build();

  @override
  DocumentationModelBuilder toBuilder() =>
      DocumentationModelBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is DocumentationModel &&
        applicationName == other.applicationName &&
        screens == other.screens &&
        workflow == other.workflow &&
        features == other.features &&
        userGuidance == other.userGuidance;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, applicationName.hashCode);
    _$hash = $jc(_$hash, screens.hashCode);
    _$hash = $jc(_$hash, workflow.hashCode);
    _$hash = $jc(_$hash, features.hashCode);
    _$hash = $jc(_$hash, userGuidance.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'DocumentationModel')
          ..add('applicationName', applicationName)
          ..add('screens', screens)
          ..add('workflow', workflow)
          ..add('features', features)
          ..add('userGuidance', userGuidance))
        .toString();
  }
}

class DocumentationModelBuilder
    implements Builder<DocumentationModel, DocumentationModelBuilder> {
  _$DocumentationModel? _$v;

  String? _applicationName;
  String? get applicationName => _$this._applicationName;
  set applicationName(String? applicationName) =>
      _$this._applicationName = applicationName;

  ListBuilder<ScreenModel>? _screens;
  ListBuilder<ScreenModel> get screens =>
      _$this._screens ??= ListBuilder<ScreenModel>();
  set screens(ListBuilder<ScreenModel>? screens) => _$this._screens = screens;

  ListBuilder<WorkflowModel>? _workflow;
  ListBuilder<WorkflowModel> get workflow =>
      _$this._workflow ??= ListBuilder<WorkflowModel>();
  set workflow(ListBuilder<WorkflowModel>? workflow) =>
      _$this._workflow = workflow;

  ListBuilder<FeatureModel>? _features;
  ListBuilder<FeatureModel> get features =>
      _$this._features ??= ListBuilder<FeatureModel>();
  set features(ListBuilder<FeatureModel>? features) =>
      _$this._features = features;

  ListBuilder<UserGuidanceModel>? _userGuidance;
  ListBuilder<UserGuidanceModel> get userGuidance =>
      _$this._userGuidance ??= ListBuilder<UserGuidanceModel>();
  set userGuidance(ListBuilder<UserGuidanceModel>? userGuidance) =>
      _$this._userGuidance = userGuidance;

  DocumentationModelBuilder();

  DocumentationModelBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _applicationName = $v.applicationName;
      _screens = $v.screens.toBuilder();
      _workflow = $v.workflow.toBuilder();
      _features = $v.features.toBuilder();
      _userGuidance = $v.userGuidance.toBuilder();
      _$v = null;
    }
    return this;
  }

  @override
  void replace(DocumentationModel other) {
    _$v = other as _$DocumentationModel;
  }

  @override
  void update(void Function(DocumentationModelBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  DocumentationModel build() => _build();

  _$DocumentationModel _build() {
    _$DocumentationModel _$result;
    try {
      _$result =
          _$v ??
          _$DocumentationModel._(
            applicationName: BuiltValueNullFieldError.checkNotNull(
              applicationName,
              r'DocumentationModel',
              'applicationName',
            ),
            screens: screens.build(),
            workflow: workflow.build(),
            features: features.build(),
            userGuidance: userGuidance.build(),
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'screens';
        screens.build();
        _$failedField = 'workflow';
        workflow.build();
        _$failedField = 'features';
        features.build();
        _$failedField = 'userGuidance';
        userGuidance.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
          r'DocumentationModel',
          _$failedField,
          e.toString(),
        );
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
