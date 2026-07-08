import 'package:built_collection/built_collection.dart';
import 'package:built_value/serializer.dart';
import 'package:built_value/standard_json_plugin.dart';
import 'package:docuflow_ai/model/documentation_model.dart';
import 'package:docuflow_ai/model/feature_model.dart';
import 'package:docuflow_ai/model/screen_model.dart';
import 'package:docuflow_ai/model/user_guidance_model.dart';
import 'package:docuflow_ai/model/workflow_model.dart';

part 'serializers.g.dart';

@SerializersFor([
  DocumentationModel,
  ScreenModel,
  FeatureModel,
  WorkflowModel,
  UserGuidanceModel,
])
final Serializers serializers = (_$serializers.toBuilder()
      ..addPlugin(StandardJsonPlugin())
      ..addBuilderFactory(
        const FullType(BuiltList, [FullType(ScreenModel)]),
        () => ListBuilder<ScreenModel>(),
      )
      ..addBuilderFactory(
        const FullType(BuiltList, [FullType(WorkflowModel)]),
        () => ListBuilder<WorkflowModel>(),
      )
      ..addBuilderFactory(
        const FullType(BuiltList, [FullType(FeatureModel)]),
        () => ListBuilder<FeatureModel>(),
      )
      ..addBuilderFactory(
        const FullType(BuiltList, [FullType(UserGuidanceModel)]),
        () => ListBuilder<UserGuidanceModel>(),
      ))
    .build();