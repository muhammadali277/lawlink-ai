class CourtModel {
  final String id;
  final String province;
  final String city;
  final String? area;
  final String courtName;
  final String courtType;

  const CourtModel({
    required this.id,
    required this.province,
    required this.city,
    this.area,
    required this.courtName,
    required this.courtType,
  });

  factory CourtModel.fromMap(Map<String, dynamic> map) {
    return CourtModel(
      id: map['id'] as String,
      province: map['province'] as String,
      city: map['city'] as String,
      area: map['area'] as String?,
      courtName: map['court_name'] as String,
      courtType: map['court_type'] as String,
    );
  }

  // Equality by id, not by object identity. Keeps things safe even
  // if the same court ever ends up loaded from two different queries.
  @override
  bool operator ==(Object other) =>
      identical(this, other) || (other is CourtModel && other.id == id);

  @override
  int get hashCode => id.hashCode;
}