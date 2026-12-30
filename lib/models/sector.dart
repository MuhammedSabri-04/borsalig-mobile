// P05 – Sektör modeli

/// Varlığın sektörü (API'de `DtoSector`).
class Sector {
  const Sector({required this.id, required this.name});

  factory Sector.fromJson(Map<String, dynamic> json) =>
      Sector(id: json['id'] as int, name: json['name'] as String);

  final int id;
  final String name;
}
