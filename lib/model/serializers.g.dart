// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'serializers.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

Serializers _$serializers =
    (Serializers().toBuilder()
          ..add(DocumentationModel.serializer)
          ..add(FeatureModel.serializer)
          ..add(ScreenModel.serializer)
          ..add(WorkflowModel.serializer)
          ..addBuilderFactory(
            const FullType(BuiltList, const [const FullType(ScreenModel)]),
            () => ListBuilder<ScreenModel>(),
          )
          ..addBuilderFactory(
            const FullType(BuiltList, const [const FullType(WorkflowModel)]),
            () => ListBuilder<WorkflowModel>(),
          )
          ..addBuilderFactory(
            const FullType(BuiltList, const [const FullType(FeatureModel)]),
            () => ListBuilder<FeatureModel>(),
          ))
        .build();

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
