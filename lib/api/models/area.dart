class Area {
  final String areaId;
  final String name;
  final String? picture;

  Area({
    required this.areaId,
    required this.name,
    this.picture,
  });

  factory Area.fromJson(Map<String, dynamic> json) {
    return Area(
      areaId: json['area_id'] as String,
      name: json['name'] as String,
      picture: json['picture'] as String?,
    );
  }

  Map<String, dynamic> toJson() => {
        'area_id': areaId,
        'name': name,
        'picture': picture,
      };
}
