import 'dart:convert';

import 'package:flet/flet.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class ModifierKeyControl extends StatefulWidget {
  final Control? parent;
  final Control control;
  final Widget? nextChild;
  final FletControlBackend backend;

  const ModifierKeyControl({
    super.key,
    required this.parent,
    required this.control,
    required this.nextChild,
    required this.backend,
  });

  @override
  State<ModifierKeyControl> createState() => _ModifierKeyControlState();
}

class _ModifierKeyControlState extends State<ModifierKeyControl> with FletStoreMixin {
  late final FocusNode _focusNode;
  bool _isShiftPressed = false;
  bool _isControlPressed = false;
  bool _isAltPressed = false;
  bool _isMetaPressed = false;

  @override
  void initState() {
    _focusNode = FocusNode();
    HardwareKeyboard.instance.addHandler(_handleKeyEvent);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _focusNode.requestFocus();
      _updateModifierStates();
    });
    widget.control.onRemove.clear();
    widget.control.onRemove.add(_onRemove);
    super.initState();
  }

  @override
  void _onRemove() {
    HardwareKeyboard.instance.removeHandler(_handleKeyEvent);
    _focusNode.dispose();
  }

  bool _handleKeyEvent(KeyEvent event) {
    _updateModifierStates();
    return false;
  }

  void _updateModifierStates() {
    final keyboard = HardwareKeyboard.instance;
    final newShift = keyboard.isShiftPressed;
    final newControl = keyboard.isControlPressed;
    final newAlt = keyboard.isAltPressed;
    final newMeta = keyboard.isMetaPressed;

    if (newShift != _isShiftPressed ||
        newControl != _isControlPressed ||
        newAlt != _isAltPressed ||
        newMeta != _isMetaPressed) {
      setState(() {
        _isShiftPressed = newShift;
        _isControlPressed = newControl;
        _isAltPressed = newAlt;
        _isMetaPressed = newMeta;
      });

      widget.backend.updateControlState(
        widget.control.id,
        {
          "shift": _isShiftPressed.toString(),
          "control": _isControlPressed.toString(),
          "alt": _isAltPressed.toString(),
          "meta": _isMetaPressed.toString(),
        },
      );

      widget.backend.triggerControlEvent(
        widget.control.id,
        "change",
        json.encode({
          "shift": _isShiftPressed,
          "control": _isControlPressed,
          "alt": _isAltPressed,
          "meta": _isMetaPressed,
        }),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    // Invisible widget
    return Focus(
      focusNode: _focusNode,
      child: const SizedBox.shrink(),
    );
  }
}
