// import 'package:built_value/built_value.dart';
// import 'package:built_value/serializer.dart';
//
// part 'workflow_model.g.dart';
//
// abstract class WorkflowModel implements Built<WorkflowModel, WorkflowModelBuilder> {
//   String get workflowName;
//
//   WorkflowModel._();
//
//   factory WorkflowModel([void Function(WorkflowModelBuilder) updates]) = _$WorkflowModel;
//
//   static Serializer<WorkflowModel> get serializer => _$workflowModelSerializer;
// }
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'workflow_model.g.dart';

abstract class WorkflowModel
    implements Built<WorkflowModel, WorkflowModelBuilder> {

  int get step;

  String get description;

  WorkflowModel._();

  factory WorkflowModel(
      [void Function(WorkflowModelBuilder) updates]) = _$WorkflowModel;

  static Serializer<WorkflowModel> get serializer =>
      _$workflowModelSerializer;
}