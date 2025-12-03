import 'package:flutter/material.dart';
import 'package:hourlychime_flutter/core/constants/colors.dart';
import 'package:hourlychime_flutter/core/services/notification_service.dart';
import 'package:hourlychime_flutter/core/utils/chime_helpers.dart';
import 'package:hourlychime_flutter/core/utils/ui_helpers.dart';
import 'package:hourlychime_flutter/data/data_sources/chime_tone_datasource.dart';
import 'package:hourlychime_flutter/data/model/user_preference.dart';
import 'package:hourlychime_flutter/data/repositories/user_preference_repository.dart';
import 'package:hourlychime_flutter/ui/widget/chime_switch.dart';

class ChimeListPage extends StatefulWidget {
  const ChimeListPage({
    super.key,
    required this.isChimeOn,
    this.checkedTimes,
    required this.userPreferenceRepository,
    required this.notificationService,
  });

  final bool isChimeOn;
  final Map<int, bool>? checkedTimes;
  final UserPreferenceRepository userPreferenceRepository;
  final NotificationService notificationService;

  @override
  State<ChimeListPage> createState() => _ChimeListPageState();
}

class _ChimeListPageState extends State<ChimeListPage> {
  UserPreferenceRepository get _userPreferenceRepository =>
      widget.userPreferenceRepository;
  NotificationService get _notificationService => widget.notificationService;

  // bool _loading = true;
  // bool _saving = true;

  UserPreference? _userPreference;
  bool get _isChimeOn => _userPreference?.isChimeOn ?? false;
  bool _isCheckedTime(TimeOfDay time) =>
      _userPreference?.checkedTimes[time.asNotificationId()] ?? false;

  Future<void> _loadPreference() async {
    try {
      final userPref = await _userPreferenceRepository.getUserPreference();
      setState(() {
        _userPreference = userPref;
        // _loading = false;
      });
    } catch (e) {
      // handle error, show snackbar, etc.
      setState(() {
        // _loading = false;
      });
    }
  }

  Future<void> _toggleChime(value) async {
    if (_userPreference != null) {
      setState(() {
        _userPreference = _userPreference!.copyWith(isChimeOn: value);
        // _saving = true;
      });

      try {
        await _userPreferenceRepository.saveUserPreference(_userPreference!);
        if (value) {
          for (final entry in _userPreference!.checkedTimes.entries.where(
            (e) => e.value,
          )) {
            final time = entry.key.asTime();
            _notificationService.scheduleDailyNotification(
              time,
              chimeToneId: _userPreference!.selectedSound,
            );
          }
        } else {
          _notificationService.cancelAllNotifications();
        }
      } catch (e) {
        setState(() {
          _userPreference = _userPreference!.copyWith(isChimeOn: !value);
        });
      } finally {
        if (mounted) {
          // setState(() {
          //   _saving = false;
          // });
        }
      }
    }
  }

  Future<void> _toggleCheckedTime(TimeOfDay time, bool? value) async {
    int notificationId = time.asNotificationId();

    if (_userPreference != null && value != null) {
      Map<int, bool> prevCheckedTimes = _userPreference!.checkedTimes;
      Map<int, bool> newCheckedTimes = Map<int, bool>.from(
        _userPreference!.checkedTimes,
      );

      newCheckedTimes[notificationId] = value;

      setState(() {
        _userPreference = _userPreference!.copyWith(
          checkedTimes: newCheckedTimes,
        );
        // _saving = true;
      });

      try {
        await _userPreferenceRepository.saveUserPreference(_userPreference!);
        // print(index * 100);
        if (value) {
          _notificationService.scheduleDailyNotification(
            time,
            chimeToneId: _userPreference!.selectedSound,
          );
        } else {
          _notificationService.cancelNotification(time);
        }
      } catch (e) {
        setState(() {
          _userPreference = _userPreference!.copyWith(
            checkedTimes: prevCheckedTimes,
          );
        });
      } finally {
        if (mounted) {
          // setState(() {
          //   _saving = false;
          // });
        }
      }
    }
  }

  void _setTone(int chimeToneId) async {
    if (_userPreference != null) {
      int prevSound = _userPreference!.selectedSound;
      setState(() {
        _userPreference = _userPreference!.copyWith(selectedSound: chimeToneId);
        // _saving = true;
      });

      try {
        await _userPreferenceRepository.saveUserPreference(_userPreference!);
        _notificationService.cancelAllNotifications();
        for (final entry in _userPreference!.checkedTimes.entries.where(
          (e) => e.value,
        )) {
          final time = entry.key.asTime();
          _notificationService.scheduleDailyNotification(
            time,
            chimeToneId: _userPreference!.selectedSound,
          );
        }
      } catch (e) {
        setState(() {
          _userPreference = _userPreference!.copyWith(selectedSound: prevSound);
        });
      } finally {
        if (mounted) {
          // setState(() {
          //   _saving = false;
          // });
        }
      }
    }
  }

  @override
  void initState() {
    _loadPreference();
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      children: [
        ListTile(
          title: Text('Hourly Chime'),
          visualDensity: VisualDensity(vertical: VisualDensity.minimumDensity),
          trailing: ChimeSwitch(
            value: _isChimeOn,
            onChanged: (value) => _toggleChime(value),
          ),
        ),
        ListTile(
          subtitle: Text(
            'Turn off Lock Screen, Notification Center and Banners for sound-only Chime.',
          ),
          visualDensity: VisualDensity(vertical: VisualDensity.minimumDensity),
        ).withDivider(height: 2),
        AnimatedSwitcher(
          duration: Durations.short4,
          child: !_isChimeOn
              ? SizedBox(height: 10)
              : Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    ...[
                      ListTile(
                        subtitle: Text('ALERT TIME'),
                        visualDensity: VisualDensity(
                          vertical: VisualDensity.minimumDensity,
                        ),
                      ),
                      const Divider(height: 2),
                      ...List<Widget>.generate(24, (index) {
                        final TimeOfDay time = (index * 100).asTime();
                        return ListTile(
                          title: Text("Every ${time.formatTimeOfDay()}"),
                          onTap: () =>
                              _toggleCheckedTime(time, !_isCheckedTime(time)),
                          trailing: Checkbox(
                            activeColor: kPrimaryColor,
                            value: _isCheckedTime(time),
                            onChanged: (bool? value) =>
                                _toggleCheckedTime(time, value),
                          ),
                          visualDensity: VisualDensity(
                            vertical: VisualDensity.minimumDensity,
                          ),
                        ).withDivider(height: index == 23 ? 0 : 2);
                      }),
                      const SizedBox(height: 30),
                      ListTile(
                        subtitle: Text('ALERT TONES'),
                        visualDensity: VisualDensity(
                          vertical: VisualDensity.minimumDensity,
                        ),
                      ).withDivider(height: 2),
                      ...List<Widget>.generate(ChimeToneData.chimes.length, (
                        index,
                      ) {
                        final int chimeId = index;
                        return ListTile(
                          title: Text(ChimeToneData.chimes[chimeId]!.name),
                          onTap: () => _setTone(chimeId),
                          trailing: Checkbox(
                            value: chimeId == _userPreference?.selectedSound,
                            activeColor: const Color(0xFFFFA000),
                            onChanged: (value) => _setTone(chimeId),
                          ),
                          visualDensity: VisualDensity(
                            vertical: VisualDensity.minimumDensity,
                          ),
                        ).withDivider(
                          height: index + 1 == ChimeToneData.chimes.length
                              ? 0
                              : 2,
                        );
                      }),
                    ],
                  ],
                ),
        ),
      ],
    );
  }
}
