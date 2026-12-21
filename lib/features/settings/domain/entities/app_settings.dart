/// Preferencias del jugador.
class AppSettings {
  const AppSettings({this.hapticsEnabled = true, this.ambientMotion = true});

  final bool hapticsEnabled;
  final bool ambientMotion;

  AppSettings copyWith({bool? hapticsEnabled, bool? ambientMotion}) {
    return AppSettings(
      hapticsEnabled: hapticsEnabled ?? this.hapticsEnabled,
      ambientMotion: ambientMotion ?? this.ambientMotion,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is AppSettings &&
      other.hapticsEnabled == hapticsEnabled &&
      other.ambientMotion == ambientMotion;

  @override
  int get hashCode => Object.hash(hapticsEnabled, ambientMotion);
}
