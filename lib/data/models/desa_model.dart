class DesaModel {
  String? id;
  String? name;
  int? screeningTarget;

  DesaModel({
    this.id,
    this.name,
    this.screeningTarget,
  });

  factory DesaModel.fromJson(Map<String, dynamic> json) {
    return DesaModel(
        id: json['id'],
        name: json['name'],
        screeningTarget: json['screening_target']);
  }
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'screening_target': screeningTarget,
    };
  }
}
