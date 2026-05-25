import 'package:flutter/material.dart';
import '../services/settings_service.dart';

class AccessibleWidget extends StatefulWidget {
  final String description;
  final VoidCallback onActivate;
  final Widget child;

  const AccessibleWidget({
    Key? key,
    required this.description,
    required this.onActivate,
    required this.child,
  }) : super(key: key);

  @override
  State<AccessibleWidget> createState() => _AccessibleWidgetState();
}

class _AccessibleWidgetState extends State<AccessibleWidget> {
  final SettingsService _settings = SettingsService();
  int _tapCount = 0;
  DateTime? _lastTapTime;

  void _handleTap() async {
    final now = DateTime.now();

    if (_lastTapTime == null ||
        now.difference(_lastTapTime!).inMilliseconds > 1000) {
      _tapCount = 1;
    } else {
      _tapCount++;
    }

    _lastTapTime = now;

    final doubleClickEnabled =
    await _settings.isDoubleClickEnabled();

    if (doubleClickEnabled) {
      if (_tapCount >= 2) {
        _tapCount = 0;
        widget.onActivate();
      }
    } else {
      _tapCount = 0;
      widget.onActivate();
    }
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: _handleTap,
      child: widget.child,
    );
  }
}

class AccessibleButton extends StatefulWidget {
  final String description;
  final String label;
  final VoidCallback onActivate;
  final Color backgroundColor;
  final Color textColor;
  final IconData icon;
  final double height;
  final bool enabled;

  const AccessibleButton({
    Key? key,
    required this.description,
    required this.label,
    required this.onActivate,
    required this.backgroundColor,
    required this.textColor,
    required this.icon,
    required this.height,
    required this.enabled,
  }) : super(key: key);

  @override
  State<AccessibleButton> createState() => _AccessibleButtonState();
}

class _AccessibleButtonState extends State<AccessibleButton> {
  final SettingsService _settings = SettingsService();
  int _tapCount = 0;
  DateTime? _lastTapTime;

  void _handleTap() async {
    if (!widget.enabled) return;

    final now = DateTime.now();

    if (_lastTapTime == null ||
        now.difference(_lastTapTime!).inMilliseconds > 1000) {
      _tapCount = 1;
    } else {
      _tapCount++;
    }

    _lastTapTime = now;

    final doubleClickEnabled =
    await _settings.isDoubleClickEnabled();

    if (doubleClickEnabled) {
      if (_tapCount >= 2) {
        _tapCount = 0;
        widget.onActivate();
      }
    } else {
      _tapCount = 0;
      widget.onActivate();
    }
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: _handleTap,
      child: Container(
        height: widget.height,
        decoration: BoxDecoration(
          gradient: widget.enabled
              ? LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              widget.backgroundColor,
              widget.backgroundColor.withOpacity(0.8),
            ],
          )
              : LinearGradient(
            colors: [
              widget.backgroundColor.withOpacity(0.5),
              widget.backgroundColor.withOpacity(0.5),
            ],
          ),
          borderRadius: BorderRadius.circular(12),
          boxShadow: widget.enabled
              ? [
            BoxShadow(
              color: widget.backgroundColor.withOpacity(0.3),
              blurRadius: 8,
              offset: const Offset(0, 4),
            ),
          ]
              : [],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              widget.icon,
              color: widget.textColor,
              size: 22,
            ),
            const SizedBox(width: 12),
            Text(
              widget.label,
              style: TextStyle(
                color: widget.textColor,
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }
}