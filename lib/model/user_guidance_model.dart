import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'user_guidance_model.g.dart';

abstract class UserGuidanceModel implements Built<UserGuidanceModel, UserGuidanceModelBuilder> {
  int get step;
  String get title;
  String get instruction;
  String get expectedResult;

  UserGuidanceModel._();
  factory UserGuidanceModel([void Function(UserGuidanceModelBuilder) updates]) = _$UserGuidanceModel;

  static Serializer<UserGuidanceModel> get serializer => _$userGuidanceModelSerializer;
}
