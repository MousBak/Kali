import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kali_app/core/network/api_client.dart'; // Import the provider from here
import 'package:kali_app/core/theme/kali_theme.dart';

// Re-export format if other files import core_providers expecting it
export 'package:kali_app/core/network/api_client.dart';
export 'package:kali_app/core/storage/secure_storage.dart';

// --- Global App State ---

final themeModeProvider = StateProvider<ThemeMode>((ref) => ThemeMode.dark);

final localeProvider = StateProvider<Locale>((ref) => const Locale('fr'));

// Used by HomeScreen and others to toggle between Light (Perte) and Dark (Masse) modes
final dualModeProvider = StateProvider<DualMode>((ref) => DualMode.light);
