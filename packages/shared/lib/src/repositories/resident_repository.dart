import '../models/user_profile.dart';

/// Resident onboarding and profile management used by the Leader app.
abstract interface class ResidentRepository {
  Future<List<UserProfile>> getResidents(String areaId);

  Future<UserProfile?> getResidentById(String id);

  /// Creates the account + resident profile, returning it with a newly issued
  /// `resident:` login QR UUID. The Leader shares that QR offline.
  Future<UserProfile> createResident(String areaId);

  Future<UserProfile> updateResident({
    required String id,
    String? name,
    String? address,
    int? familyCount,
    String? photoKey,
  });

  Future<void> deleteResident(String id);
}
