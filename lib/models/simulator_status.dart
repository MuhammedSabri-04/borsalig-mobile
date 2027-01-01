// P13 – Simülatörün durumu

/// Fiyat simülatörü çalışıyor mu (API'de `DtoSimulator`).
class SimulatorStatus {
  const SimulatorStatus({
    required this.isRunning,
    required this.intervalSeconds,
  });

  factory SimulatorStatus.fromJson(Map<String, dynamic> json) =>
      SimulatorStatus(
        isRunning: json['running'] as bool,
        intervalSeconds: json['intervalSeconds'] as int,
      );

  final bool isRunning;

  /// Fiyatların değişme aralığı.
  final int intervalSeconds;
}
