class DesaModel {
  String? id;
  String? name;
  String? puskesmas;
  int? screeningTarget;

  DesaModel({
    this.id,
    this.name,
    this.puskesmas,
    this.screeningTarget,
  });

  factory DesaModel.fromJson(Map<String, dynamic> json) {
    return DesaModel(
      id: json['id'],
      name: json['name'],
      puskesmas: json['puskesmas'],
      screeningTarget: json['screening_target'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'puskesmas': puskesmas,
      'screening_target': screeningTarget,
    };
  }
}
