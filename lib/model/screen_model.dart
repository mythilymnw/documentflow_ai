import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'screen_model.g.dart';

abstract class ScreenModel implements Built<ScreenModel, ScreenModelBuilder> {
  String get screenName;

  ScreenModel._();

  factory ScreenModel([void Function(ScreenModelBuilder) updates]) = _$ScreenModel;

  static Serializer<ScreenModel> get serializer => _$screenModelSerializer;
}
