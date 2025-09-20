// lib/rag/rag_models.dart
class Hospital {
  final String name;
  final String address;
  final String? phone;
  final double lat;
  final double lng;
  final double? distanceKm;

  Hospital({
    required this.name,
    required this.address,
    this.phone,
    required this.lat,
    required this.lng,
    this.distanceKm,
  });

  factory Hospital.fromJson(Map<String, dynamic> j) => Hospital(
    name: (j['name'] ?? '') as String,
    address: (j['address'] ?? '') as String,
    phone: j['phone'] as String?,
    lat: (j['lat'] ?? 0).toDouble(),
    lng: (j['lng'] ?? 0).toDouble(),
    distanceKm:
        j['distanceKm'] == null ? null : (j['distanceKm'] as num).toDouble(),
  );
}

class RagResponse {
  final String answer;
  final String severity;
  final List<Hospital> hospitals;

  RagResponse({
    required this.answer,
    required this.severity,
    required this.hospitals,
  });

  factory RagResponse.fromJson(Map<String, dynamic> j) => RagResponse(
    answer: (j['answer'] ?? '') as String,
    severity: (j['severity'] ?? 'routine') as String,
    hospitals:
        ((j['hospitals'] ?? []) as List)
            .map((e) => Hospital.fromJson(e as Map<String, dynamic>))
            .toList(),
  );
}
