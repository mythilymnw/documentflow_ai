import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'feature_model.g.dart';

abstract class FeatureModel implements Built<FeatureModel, FeatureModelBuilder> {
  /// The name of the feature.
  String get featureName;

  /// A description of the feature.
  String get description;

  FeatureModel._();

  factory FeatureModel([void Function(FeatureModelBuilder) updates]) = _$FeatureModel;

  static Serializer<FeatureModel> get serializer => _$featureModelSerializer;
}
