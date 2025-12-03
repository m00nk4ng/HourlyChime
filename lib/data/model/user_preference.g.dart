// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'user_preference.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_UserPreference _$UserPreferenceFromJson(Map<String, dynamic> json) =>
    _UserPreference(
      isChimeOn: json['isChimeOn'] as bool? ?? false,
      checkedTimes:
          (json['checkedTimes'] as Map<String, dynamic>?)?.map(
            (k, e) => MapEntry(int.parse(k), e as bool),
          ) ??
          const <int, bool>{},
      selectedSound: (json['selectedSound'] as num?)?.toInt() ?? 0,
    );

Map<String, dynamic> _$UserPreferenceToJson(_UserPreference instance) =>
    <String, dynamic>{
      'isChimeOn': instance.isChimeOn,
      'checkedTimes': instance.checkedTimes.map(
        (k, e) => MapEntry(k.toString(), e),
      ),
      'selectedSound': instance.selectedSound,
    };
