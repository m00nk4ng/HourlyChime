import 'package:hourlychime_flutter/data/model/user_preference.dart';
import 'package:hourlychime_flutter/data/data_sources/user_preference_datasource.dart';

class UserPreferenceRepository {
  final UserPreferenceDataSource local;

  UserPreferenceRepository({required this.local});

  Future<UserPreference> getUserPreference() async {
    final Map<String, dynamic> userPreferenceJson = await local
        .readUserPreference();
    UserPreference userPreference = UserPreference.fromJson(userPreferenceJson);

    if (userPreference.checkedTimes.isEmpty) {
      userPreference = userPreference.copyWith(
        checkedTimes: {
          0: false,
          100: false,
          200: false,
          300: false,
          400: false,
          500: false,
          600: false,
          700: false,
          800: false,
          900: true,
          1000: true,
          1100: true,
          1200: true,
          1300: true,
          1400: true,
          1500: true,
          1600: true,
          1700: true,
          1800: true,
          1900: true,
          2000: true,
          2100: true,
          2200: true,
          2300: false,
        },
      );
    }

    return userPreference;
  }

  Future<void> saveUserPreference(UserPreference userPreference) async {
    local.saveUserPreference(userPreference.toJson());
  }
}
