import 'package:flutter/material.dart';
import 'package:hourlychime_flutter/data/data_sources/chime_tone_datasource.dart';

dynamic getChimeToneFileName(int id, {TimeOfDay? time}) {
  if (id == 10 && time != null && time.minute == 0) {
    return ChimeToneData.chimes[id]?.fileName[time.hour];
  } else if (id == 10) {
    throw Exception('Invalid chime id: $id');
  }
  return ChimeToneData.chimes[id]?.fileName;
}

extension TimeOfDayUtils on TimeOfDay {
  String formatTimeOfDay() {
    final h = hourOfPeriod == 0 ? 12 : hourOfPeriod;
    final m = minute.toString().padLeft(2, '0');
    final p = period == DayPeriod.am ? 'AM' : 'PM';

    return '$h:$m $p';
  }

  int asNotificationId() {
    return hour * 100 + minute;
  }
}

extension NotificationIdUtils on int {
  TimeOfDay asTime() {
    if (this < 0 || 2359 < this) {
      throw Exception('Invalid chime id: $this');
    }
    final hour = this ~/ 100;
    final minute = this % 100;
    return TimeOfDay(hour: hour, minute: minute);
  }
}
