import 'package:freezed_annotation/freezed_annotation.dart';

part 'user_preference.freezed.dart';
part 'user_preference.g.dart';

@freezed
abstract class UserPreference with _$UserPreference {
  const UserPreference._();

  const factory UserPreference({
    @Default(false) bool isChimeOn,
    @Default(<int, bool>{}) Map<int, bool> checkedTimes,
    @Default(0) int selectedSound,
  }) = _UserPreference;

  factory UserPreference.fromJson(Map<String, dynamic> json) =>
      _$UserPreferenceFromJson(json);
}
