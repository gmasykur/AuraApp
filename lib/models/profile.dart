// ==========================================
// FILE: lib/models/profile.dart
// ==========================================
class Profile {
  final int? id;
  final String name;
  final String hardwareId;
  final bool biometricEnabled;

  Profile({
    this.id,
    required this.name,
    required this.hardwareId,
    this.biometricEnabled = true,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'hardwareId': hardwareId,
      'biometricEnabled': biometricEnabled ? 1 : 0,
    };
  }

  factory Profile.fromMap(Map<String, dynamic> map) {
    return Profile(
      id: map['id'],
      name: map['name'],
      hardwareId: map['hardwareId'],
      biometricEnabled: map['biometricEnabled'] == 1,
    );
  }
}