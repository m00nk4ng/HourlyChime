import 'package:hourlychime_flutter/core/constants/chime_tone_key.dart';
import 'package:hourlychime_flutter/data/model/chime_tone.dart';

class ChimeToneData {
  static final Map<int, ChimeTone> chimes = {
    0: ChimeTone(
      id: 0,
      name: ChimeToneKeys.chimeNameDefault,
      fileName: ChimeToneKeys.fileNone,
    ),
    1: ChimeTone(
      id: 1,
      name: ChimeToneKeys.chimeNameCuckooClock,
      fileName: ChimeToneKeys.fileCuckoo1,
    ),
    2: ChimeTone(
      id: 2,
      name: ChimeToneKeys.chimeNameEchoedCuckooClock,
      fileName: ChimeToneKeys.fileCuckoo2,
    ),
    3: ChimeTone(
      id: 3,
      name: ChimeToneKeys.chimeNameCuckoo,
      fileName: ChimeToneKeys.fileCuckoo3,
    ),
    4: ChimeTone(
      id: 4,
      name: ChimeToneKeys.chimeNameBellTower,
      fileName: ChimeToneKeys.fileBell1,
    ),
    5: ChimeTone(
      id: 5,
      name: ChimeToneKeys.chimeNameHandBell,
      fileName: ChimeToneKeys.fileBell2,
    ),
    6: ChimeTone(
      id: 6,
      name: ChimeToneKeys.chimeNameChurchBell,
      fileName: ChimeToneKeys.fileBell3,
    ),
    7: ChimeTone(
      id: 7,
      name: ChimeToneKeys.chimeNameBark,
      fileName: ChimeToneKeys.fileDog1,
    ),
    8: ChimeTone(
      id: 8,
      name: ChimeToneKeys.chimeNameTimePassing,
      fileName: ChimeToneKeys.fileElectric1,
    ),
    9: ChimeTone(
      id: 9,
      name: ChimeToneKeys.chimeNameMarimba,
      fileName: ChimeToneKeys.fileElectric2,
    ),
    10: ChimeTone(
      id: 10,
      name: ChimeToneKeys.chimeNameSpeakingClock,
      fileName: ChimeToneKeys.speakingClockFiles,
    ),
    11: ChimeTone(
      id: 11,
      name: ChimeToneKeys.chimeNameWristwatch,
      fileName: ChimeToneKeys.fileWristwatch,
    ),
  };
}
