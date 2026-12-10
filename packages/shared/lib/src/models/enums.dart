/// Application roles.
enum Role {
  admin('admin'),
  leader('leader'),
  resident('resident'),
  collector('collector');

  const Role(this.wireValue);

  final String wireValue;
}

/// Lifecycle of an additional/event pickup request.
enum PickupStatus {
  submitted('submitted'),
  reviewed('reviewed'),
  scheduled('scheduled'),
  completed('completed'),
  rejected('rejected');

  const PickupStatus(this.wireValue);

  final String wireValue;

  bool get isFinal => this == completed || this == rejected;
}

/// Lifecycle of a sanitation dues payment.
enum PaymentStatus {
  unpaid('unpaid'),
  pendingConfirmation('pendingConfirmation'),
  paid('paid'),
  rejected('rejected');

  const PaymentStatus(this.wireValue);

  final String wireValue;

  bool get isSettled => this == paid || this == rejected;
}

/// Payment methods. Only [cash] is active in the MVP.
enum PaymentMethod {
  cash('cash'),
  bankTransfer('bankTransfer'),
  qris('qris');

  const PaymentMethod(this.wireValue);

  final String wireValue;
}

/// Lifecycle of a Leader -> Collector cash deposit handover.
enum HandoverStatus {
  waitingConfirmation('waitingConfirmation'),
  confirmed('confirmed');

  const HandoverStatus(this.wireValue);

  final String wireValue;
}

/// Lifecycle of a collector scan.
enum CollectionStatus {
  inProgress('inProgress'),
  completed('completed');

  const CollectionStatus(this.wireValue);

  final String wireValue;
}

/// Dominant waste category recorded by the collector.
enum WasteCategory {
  organic('organic'),
  inorganic('inorganic'),
  mixed('mixed');

  const WasteCategory(this.wireValue);

  final String wireValue;
}

/// Estimated waste volume based on vehicle/container capacity.
enum EstimatedVolume {
  small(capacityLiters: 120, label: 'Tong'),
  medium(capacityLiters: 320, label: 'Gerobak Sedang'),
  large(capacityLiters: 450, label: 'Gerobak Besar'),
  extraLarge(capacityLiters: 800, label: 'Mobil Bak');

  const EstimatedVolume({required this.capacityLiters, required this.label});

  /// Container capacity in liters.
  final int capacityLiters;

  /// Indonesian container label shown in the volume selector.
  final String label;

  double get cubicMeters => capacityLiters / 1000;

  /// Returns the smallest category that fits [liters].
  static EstimatedVolume fromLiters(num liters) {
    for (final volume in values) {
      if (liters <= volume.capacityLiters) return volume;
    }
    return EstimatedVolume.extraLarge;
  }
}
