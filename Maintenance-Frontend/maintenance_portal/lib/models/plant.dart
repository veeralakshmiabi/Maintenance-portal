class Plant {
  final String mainEngineer;
  final String werks;
  final String? name1;
  final String? ort01;

  Plant({
    required this.mainEngineer,
    required this.werks,
    this.name1,
    this.ort01,
  });

  factory Plant.fromJson(Map<String, dynamic> json) {
    return Plant(
      mainEngineer: json['main_engineer'] ?? '',
      werks: json['werks'] ?? '',
      name1: json['name1'],
      ort01: json['ort01'],
    );
  }
}

class PlantListResponse {
  final bool success;
  final String engineer;
  final int count;
  final List<Plant> plants;
  final String timestamp;

  PlantListResponse({
    required this.success,
    required this.engineer,
    required this.count,
    required this.plants,
    required this.timestamp,
  });

  factory PlantListResponse.fromJson(Map<String, dynamic> json) {
    return PlantListResponse(
      success: json['success'] ?? false,
      engineer: json['engineer'] ?? '',
      count: json['count'] ?? 0,
      plants: (json['plants'] as List<dynamic>?)
              ?.map((plant) => Plant.fromJson(plant))
              .toList() ?? [],
      timestamp: json['timestamp'] ?? '',
    );
  }
}

class PlantDetailsResponse {
  final bool success;
  final String plant;
  final int count;
  final List<Plant> plants;
  final String timestamp;

  PlantDetailsResponse({
    required this.success,
    required this.plant,
    required this.count,
    required this.plants,
    required this.timestamp,
  });

  factory PlantDetailsResponse.fromJson(Map<String, dynamic> json) {
    return PlantDetailsResponse(
      success: json['success'] ?? false,
      plant: json['plant'] ?? '',
      count: json['count'] ?? 0,
      plants: (json['plants'] as List<dynamic>?)
              ?.map((plant) => Plant.fromJson(plant))
              .toList() ?? [],
      timestamp: json['timestamp'] ?? '',
    );
  }
}