import 'package:flutter/material.dart';

extension OpacityUtils on double {
  int getAlpha() => (255 * this).round();
}

extension AlignmentUtils on Widget {
  Widget withRotation(double rotation) {
    return Transform.rotate(angle: rotation, child: this);
  }

  Widget withAlign(Alignment alignment) {
    return Align(alignment: alignment, child: this);
  }
}

extension PaddingUtils on Widget {
  Widget withDivider({double height = 2}) {
    if (height == 0) {
      return this;
    }
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        this,
        Divider(height: height),
      ],
    );
  }
}
