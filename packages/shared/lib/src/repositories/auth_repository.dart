import '../models/enums.dart';
import '../models/user_profile.dart';

/// Authentication and session profile operations.
abstract interface class AuthRepository {
  Future<UserProfile> loginAdmin({
    required String username,
    required String password,
  });

  /// Signs in by scanning a UUID QR for [role].
  ///
  /// A Resident scanning an unassigned `ResidentID` gets an incomplete profile
  /// that must be completed before using the app.
  Future<UserProfile> loginWithQr({required String rawQr, required Role role});

  Future<UserProfile> updateProfile({
    required String userId,
    String? name,
    String? blockAddress,
    int? familyCount,
  });

  Future<UserProfile?> currentUser();

  Future<void> logout();
}
