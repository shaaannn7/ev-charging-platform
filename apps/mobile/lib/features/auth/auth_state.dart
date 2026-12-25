import 'package:flutter_riverpod/flutter_riverpod.dart';

class SessionState {
  const SessionState({
    required this.isGuest,
    required this.isAuthenticated,
    this.userId,
    this.phoneE164,
    this.displayName,
    this.primaryVehicleId,
    this.primaryVehicleLabel,
    this.primaryVehicleIsUnverified = false,
    this.locationPermissionGranted = false,
    this.languageCode = 'en',
  });

  final bool isGuest;
  final bool isAuthenticated;
  final String? userId;
  final String? phoneE164;
  final String? displayName;
  final String? primaryVehicleId;
  final String? primaryVehicleLabel;
  final bool primaryVehicleIsUnverified;
  final bool locationPermissionGranted;
  final String languageCode;

  SessionState copyWith({
    bool? isGuest,
    bool? isAuthenticated,
    String? userId,
    String? phoneE164,
    String? displayName,
    String? primaryVehicleId,
    String? primaryVehicleLabel,
    bool? primaryVehicleIsUnverified,
    bool clearPrimaryVehicle = false,
    bool? locationPermissionGranted,
    String? languageCode,
  }) {
    return SessionState(
      isGuest: isGuest ?? this.isGuest,
      isAuthenticated: isAuthenticated ?? this.isAuthenticated,
      userId: userId ?? this.userId,
      phoneE164: phoneE164 ?? this.phoneE164,
      displayName: displayName ?? this.displayName,
      primaryVehicleId: clearPrimaryVehicle
          ? null
          : (primaryVehicleId ?? this.primaryVehicleId),
      primaryVehicleLabel: clearPrimaryVehicle
          ? null
          : (primaryVehicleLabel ?? this.primaryVehicleLabel),
      primaryVehicleIsUnverified: clearPrimaryVehicle
          ? false
          : (primaryVehicleIsUnverified ?? this.primaryVehicleIsUnverified),
      locationPermissionGranted:
          locationPermissionGranted ?? this.locationPermissionGranted,
      languageCode: languageCode ?? this.languageCode,
    );
  }
}

class SessionNotifier extends Notifier<SessionState> {
  @override
  SessionState build() => const SessionState(isGuest: true, isAuthenticated: false);

  void continueAsGuest() {
    state = state.copyWith(isGuest: true, isAuthenticated: false);
  }

  void setLanguage(String code) {
    state = state.copyWith(languageCode: code);
  }

  void setLocationGranted(bool granted) {
    state = state.copyWith(locationPermissionGranted: granted);
  }

  void setDisplayName(String name) {
    final trimmed = name.trim();
    state = state.copyWith(displayName: trimmed.isEmpty ? null : trimmed);
  }

  void setAuthenticated({required String userId, required String phoneE164}) {
    state = state.copyWith(
      isGuest: false,
      isAuthenticated: true,
      userId: userId,
      phoneE164: phoneE164,
    );
  }

  void setPrimaryVehicle(
    String label, {
    String? vehicleId,
    bool isUnverified = false,
  }) {
    state = state.copyWith(
      primaryVehicleId: vehicleId,
      primaryVehicleLabel: label,
      primaryVehicleIsUnverified: isUnverified,
    );
  }

  void clearPrimaryVehicle() {
    state = state.copyWith(clearPrimaryVehicle: true);
  }

  void signOutToGuest() {
    state = const SessionState(isGuest: true, isAuthenticated: false);
  }
}

final sessionProvider =
    NotifierProvider<SessionNotifier, SessionState>(SessionNotifier.new);
