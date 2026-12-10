import 'enums.dart';

/// A signed-in user across any of the four apps.
final class UserProfile {
  const UserProfile({
    required this.id,
    required this.role,
    this.name,
    this.areaId,
    this.blockAddress,
    this.familyCount = 0,
  });

  final String id;
  final Role role;

  /// Null until the user sets it after QR sign-in.
  final String? name;

  /// Area bound by the QR login.
  final String? areaId;

  /// Resident block/address, e.g. `Blok A2 No. 05`.
  final String? blockAddress;

  /// Number of family members, editable by the Leader.
  final int familyCount;

  bool get isProfileComplete =>
      (name?.trim().isNotEmpty ?? false) &&
      (blockAddress?.trim().isNotEmpty ?? false);

  String get displayName =>
      (name?.trim().isNotEmpty ?? false) ? name! : role.wireValue;

  UserProfile copyWith({
    String? id,
    Role? role,
    String? name,
    String? areaId,
    String? blockAddress,
    int? familyCount,
  }) {
    return UserProfile(
      id: id ?? this.id,
      role: role ?? this.role,
      name: name ?? this.name,
      areaId: areaId ?? this.areaId,
      blockAddress: blockAddress ?? this.blockAddress,
      familyCount: familyCount ?? this.familyCount,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is UserProfile &&
      other.id == id &&
      other.role == role &&
      other.name == name &&
      other.areaId == areaId &&
      other.blockAddress == blockAddress &&
      other.familyCount == familyCount;

  @override
  int get hashCode =>
      Object.hash(id, role, name, areaId, blockAddress, familyCount);

  @override
  String toString() => 'UserProfile($displayName, role: ${role.wireValue})';
}
