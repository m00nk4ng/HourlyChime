import 'package:flutter/material.dart';
import 'package:hourlychime_flutter/core/constants/colors.dart';
import 'package:hourlychime_flutter/core/utils/ui_helpers.dart';

class ChimeSwitch extends StatefulWidget {
  const ChimeSwitch({
    super.key,
    required this.value,
    required this.onChanged,
    this.size = const Size(80, 36),
  });

  final bool value;
  final ValueChanged<bool> onChanged;
  final Size size;

  @override
  State<ChimeSwitch> createState() => _ChimeSwitchState();
}

class _ChimeSwitchState extends State<ChimeSwitch>
    with TickerProviderStateMixin {
  // For the thumb animation
  late final AnimationController _positionController;
  late final Animation<double> _thumbPosition;
  late final Animation<double> _draggedThumbPosition;
  late final Animation<double> _bellColor;

  // For the ring animation
  late final AnimationController _ringController;
  late final Animation<double> _bellRotation;

  double _dragValue = 0.0;
  bool _isDragging = false;

  Size get trackSize => widget.size;
  double get thumbDiameter => widget.size.height - 8;

  void _onTap() => widget.onChanged(!widget.value);

  void _onDragStart(DragStartDetails details) {
    _isDragging = true;
    _dragValue = _positionController.value;
  }

  void _onDragUpdate(DragUpdateDetails details) {
    if (!_isDragging) return;

    final delta = details.primaryDelta ?? 0.0;
    // Scale drag distance relative to total width of the switch
    final dragDelta = delta / widget.size.width;

    // TODO: This works for now, but figure out why the drag delta is not proportional the relative size.
    _dragValue = (_dragValue + dragDelta * 3).clamp(0.0, 1.0);
    _positionController.value = _dragValue;
  }

  void _onDragEnd(DragEndDetails details) {
    final valueNow = _positionController.value;
    final shouldTurnOn = valueNow >= 0.5;

    if (shouldTurnOn != widget.value) {
      widget.onChanged(shouldTurnOn);
    } else {
      _positionController.animateTo(
        shouldTurnOn ? 1.0 : 0.0,
        duration: const Duration(milliseconds: 180),
      );
    }
    _isDragging = false;
  }

  void _playRingAnimation() {
    _ringController
      ..stop()
      ..reset()
      ..forward();
  }

  void _stopRingAnimation() {
    _ringController
      ..stop()
      ..reset();
  }

  @override
  void initState() {
    super.initState();

    _positionController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );

    _thumbPosition = CurvedAnimation(
      parent: _positionController,
      curve: Curves.easeInOutBack,
    );

    _draggedThumbPosition = CurvedAnimation(
      parent: _positionController,
      curve: Curves.linear,
    );

    _bellColor = CurvedAnimation(
      parent: _positionController,
      curve: Curves.easeInOut,
    );

    if (widget.value) {
      _positionController.value = 1.0;
    } else {
      _positionController.value = 0.0;
    }

    _ringController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );

    _bellRotation = TweenSequence<double>([
      TweenSequenceItem(tween: Tween(begin: 0.0, end: 0.25), weight: 1),
      TweenSequenceItem(tween: Tween(begin: 0.25, end: -0.25), weight: 1),
      TweenSequenceItem(tween: Tween(begin: -0.25, end: 0.15), weight: 1),
      TweenSequenceItem(tween: Tween(begin: 0.15, end: -0.1), weight: 1),
      TweenSequenceItem(tween: Tween(begin: -0.1, end: 0.0), weight: 1),
    ]).animate(CurvedAnimation(parent: _ringController, curve: Curves.easeOut));
  }

  @override
  void didUpdateWidget(covariant ChimeSwitch oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.value != widget.value) {
      if (widget.value) {
        _positionController.forward();
        _playRingAnimation();
      } else {
        _positionController.reverse();
        _stopRingAnimation();
      }
    }
  }

  @override
  void dispose() {
    _positionController.dispose();
    _ringController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: _onTap,
      onHorizontalDragStart: _onDragStart,
      onHorizontalDragUpdate: _onDragUpdate,
      onHorizontalDragEnd: _onDragEnd,
      child: SwitchTrack(
        size: widget.size,
        trackColor: kTrackColor,
        child: AnimatedBuilder(
          animation: Listenable.merge([_positionController, _ringController]),
          builder: (context, _) {
            final t = _isDragging
                ? _draggedThumbPosition.value
                : _thumbPosition.value;
            final Alignment? thumbAlignment = Alignment.lerp(
              Alignment(-1, 0),
              Alignment(1, 0),
              t,
            );
            final Color? thumbColor = Color.lerp(
              kInactiveThumbColor,
              kPrimaryColor,
              t,
            );

            final bellTicker = _bellColor.value;
            final leftIconColor = kPrimaryColor.withAlpha(
              bellTicker.getAlpha(),
            );
            final rightIconColor = kInactiveThumbColor.withAlpha(
              (1 - bellTicker).getAlpha(),
            );

            return Stack(
              alignment: Alignment.center,
              children: [
                SwitchIcon(
                  Icons.notifications_off_rounded,
                  diameter: trackSize.height,
                  color: rightIconColor,
                ).withAlign(Alignment.centerRight),
                SwitchIcon(
                      Icons.notifications_active_rounded,
                      diameter: trackSize.height,
                      color: leftIconColor,
                    )
                    .withRotation(_bellRotation.value)
                    .withAlign(Alignment.centerLeft),
                SwitchThumb(
                  diameter: thumbDiameter,
                  color: thumbColor,
                ).withAlign(thumbAlignment!),
              ],
            );
          },
        ),
      ),
    );
  }
}

class SwitchTrack extends StatelessWidget {
  const SwitchTrack({
    super.key,
    required this.size,
    required this.trackColor,
    this.borderThickness = 5.0,
    this.child,
  });

  final Size size;
  final Color trackColor;
  final Widget? child;
  final double borderThickness;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: size.height + borderThickness,
      width: size.width + borderThickness,
      padding: const EdgeInsets.all(2.5),
      decoration: BoxDecoration(
        color: trackColor,
        borderRadius: BorderRadius.circular(
          (size.height + borderThickness) / 2,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(0.1.getAlpha()),
            spreadRadius: 1,
            blurRadius: 5,
            offset: Offset(0, 3),
          ),
        ],
      ),
      child: Center(
        child: Container(
          height: size.height,
          width: size.width,
          decoration: BoxDecoration(
            color: Theme.of(context).scaffoldBackgroundColor,
            borderRadius: BorderRadius.circular(size.height / 2),
          ),
          child: child,
        ),
      ),
    );
  }
}

class SwitchThumb extends StatelessWidget {
  const SwitchThumb({super.key, required this.diameter, required this.color});

  final double diameter;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: diameter,
      height: diameter,
      margin: const EdgeInsets.symmetric(horizontal: 4),
      decoration: BoxDecoration(color: color, shape: BoxShape.circle),
      child: Center(
        child: Container(
          margin: const EdgeInsets.all(6),
          decoration: BoxDecoration(
            color: Theme.of(
              context,
            ).scaffoldBackgroundColor.withAlpha(0.8.getAlpha()),
            shape: BoxShape.circle,
          ),
        ),
      ),
    );
  }
}

// TODO: maybe expand this functionality to support text as well.
class SwitchIcon extends StatelessWidget {
  const SwitchIcon(
    this.icon, {
    super.key,
    required this.diameter,
    required this.color,
  });

  final double diameter;
  final Color color;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: diameter,
      height: diameter,
      child: Center(child: Icon(icon, color: color)),
    );
  }
}
