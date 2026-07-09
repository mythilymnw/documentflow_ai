import 'package:built_collection/built_collection.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';
import 'package:docuflow_ai/model/feature_model.dart';
import 'package:docuflow_ai/model/screen_model.dart';
import 'package:docuflow_ai/model/user_guidance_model.dart';
import 'package:docuflow_ai/model/workflow_model.dart';

part 'documentation_model.g.dart';

abstract class DocumentationModel implements Built<DocumentationModel, DocumentationModelBuilder> {
  String get applicationName;

  // Fields are now nullable to handle cases where the AI might omit them.
  BuiltList<ScreenModel>? get screens;
  BuiltList<WorkflowModel>? get workflow;
  BuiltList<FeatureModel>? get features;
  BuiltList<UserGuidanceModel>? get userGuidance;

  DocumentationModel._();

  factory DocumentationModel([void Function(DocumentationModelBuilder) updates]) = _$DocumentationModel;

  static Serializer<DocumentationModel> get serializer => _$documentationModelSerializer;
}