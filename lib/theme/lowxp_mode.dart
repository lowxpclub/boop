import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Dusk is the default world; Warm Paper is the light toggle.
enum LowxpMode {
  dusk('DUSK', ThemeMode.dark),
  paper('WARM PAPER', ThemeMode.light);

  const LowxpMode(this.label, this.themeMode);
  final String label;
  final ThemeMode themeMode;
}

class LowxpModeController extends Notifier<LowxpMode> {
  @override
  LowxpMode build() => LowxpMode.dusk;

  void set(LowxpMode mode) => state = mode;

  void toggle() =>
      state = state == LowxpMode.dusk ? LowxpMode.paper : LowxpMode.dusk;
}

final lowxpModeProvider = NotifierProvider<LowxpModeController, LowxpMode>(
  LowxpModeController.new,
);
