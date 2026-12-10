import '../models/user_profile.dart';

/// Resident onboarding and profile management used by the Leader app.
abstract interface class ResidentRepository {
  Future<List<UserProfile>> getResidents(String areaId);

  Future<UserProfile?> getResidentById(String id);

  /// Creates a new unassigned `ResidentID` UUID QR for [areaId].
  Future<String> generateResidentQr(String areaId);

  Future<List<String>> getUnassignedResidentQrCodes(String areaId);

  Future<UserProfile> updateResident({
    required String id,
    String? name,
    String? blockAddress,
    int? familyCount,
  });

  Future<void> deleteResident(String id);
}
