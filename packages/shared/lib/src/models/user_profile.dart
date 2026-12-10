import 'enums.dart';

/// A signed-in user with the flattened view of their identity and role profile.
///
/// The backend stores this as one `users` row plus one `user_*` profile row
/// (see `docs/database/erd.md`). The Dart model keeps the two parts together so
/// screens can read `name`, `areaId`, `address`, etc. without extra joins.
final class UserProfile {
  const UserProfile({
    required this.id,
    required this.role,
    this.email,
    this.phone,
    this.password,
    this.active = true,
    this.profileId,
    this.areaId,
    this.loginQrId,
    this.name,
    this.photoKey,
    this.address,
    this.familyCount = 0,
  });

  /// Account id (`users.id`).
  final String id;

  final Role role;

  /// Login identifiers. Exactly one is required for Admin; null for QR roles.
  final String? email;
  final String? phone;

  /// Hashed password only (never plaintext). Null for QR roles.
  final String? password;

  /// `users.active` — a deactivated account cannot sign in.
  final bool active;

  /// Primary key of the role profile row (`user_admins.id`, etc.).
  final String? profileId;

  /// Bound Area (`user_leaders.area_id`, etc.). Null for Admin.
  final String? areaId;

  /// QR UUID issued by Admin (Leader/Collector) or Leader (Resident).
  final String? loginQrId;

  /// Null until the user sets it after QR sign-in.
  final String? name;

  /// Object-storage filename with extension, e.g. `avatar-01.png`.
  final String? photoKey;

  /// Resident address (other roles leave this null).
  final String? address;

  /// Resident family count; `0` means not set.
  final int familyCount;

  bool get isProfileComplete {
    final hasName = (name?.trim().isNotEmpty ?? false);
    if (role == Role.resident) {
      return hasName && (address?.trim().isNotEmpty ?? false);
    }
    return hasName;
  }

  String get displayName =>
      (name?.trim().isNotEmpty ?? false) ? name! : role.wireValue;

  /// Raw QR payload (`<type>:<uuid>`) for this role, when one exists.
  String? get loginQr => loginQrId == null ? null : '${role.wireValue}:$loginQrId';

  UserProfile copyWith({
    String? id,
    Role? role,
    String? email,
    String? phone,
    String? password,
    bool? active,
    String? profileId,
    String? areaId,
    String? loginQrId,
    String? name,
    String? photoKey,
    String? address,
    int? familyCount,
  }) {
    return UserProfile(
      id: id ?? this.id,
      role: role ?? this.role,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      password: password ?? this.password,
      active: active ?? this.active,
      profileId: profileId ?? this.profileId,
      areaId: areaId ?? this.areaId,
      loginQrId: loginQrId ?? this.loginQrId,
      name: name ?? this.name,
      photoKey: photoKey ?? this.photoKey,
      address: address ?? this.address,
      familyCount: familyCount ?? this.familyCount,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is UserProfile &&
      other.id == id &&
      other.role == role &&
      other.email == email &&
      other.phone == phone &&
      other.password == password &&
      other.active == active &&
      other.profileId == profileId &&
      other.areaId == areaId &&
      other.loginQrId == loginQrId &&
      other.name == name &&
      other.photoKey == photoKey &&
      other.address == address &&
      other.familyCount == familyCount;

  @override
  int get hashCode => Object.hash(
    id,
    role,
    email,
    phone,
    password,
    active,
    profileId,
    areaId,
    loginQrId,
    name,
    photoKey,
    address,
    familyCount,
  );

  @override
  String toString() => 'UserProfile($displayName, role: ${role.wireValue})';
}
