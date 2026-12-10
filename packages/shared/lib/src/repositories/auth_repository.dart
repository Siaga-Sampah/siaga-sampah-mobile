import '../models/enums.dart';
import '../models/user_profile.dart';

/// Authentication and session profile operations.
abstract interface class AuthRepository {
  /// Admin signs in with an [identifier] (email or phone) and a password.
  Future<UserProfile> loginAdmin({
    required String identifier,
    required String password,
  });

  /// Signs in by scanning a UUID QR for [role].
  ///
  /// The QR must be the role login QR (`leader:` / `collector:` / `resident:`)
  /// issued by Admin (Leader/Collector) or Leader (Resident).
  Future<UserProfile> loginWithQr({required String rawQr, required Role role});

  Future<UserProfile> updateProfile({
    required String userId,
    String? name,
    String? address,
    int? familyCount,
    String? photoKey,
  });

  Future<UserProfile?> currentUser();

  Future<void> logout();
}
