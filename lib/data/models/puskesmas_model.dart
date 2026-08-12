import 'package:cloud_firestore/cloud_firestore.dart';

class PuskesmasModel {
  String? id;
  String? name;
  String? phone;
  String? address;
  DateTime? createdAt;
  bool? isActive;
  int? screeningTarget;

  PuskesmasModel({
    this.id,
    this.name,
    this.phone,
    this.address,
    this.createdAt,
    this.isActive,
    this.screeningTarget,
  });

  factory PuskesmasModel.fromJson(Map<String, dynamic> json, [String? docId]) {
    final rawCreatedAt = json['createdAt'] ?? json['created_at'];
    DateTime? parsedCreatedAt;

    if (rawCreatedAt is Timestamp) {
      parsedCreatedAt = rawCreatedAt.toDate();
    } else if (rawCreatedAt is String) {
      parsedCreatedAt = DateTime.tryParse(rawCreatedAt);
    } else if (rawCreatedAt is DateTime) {
      parsedCreatedAt = rawCreatedAt;
    } else if (rawCreatedAt is int) {
      parsedCreatedAt = DateTime.fromMillisecondsSinceEpoch(rawCreatedAt);
    }

    return PuskesmasModel(
      id: docId ?? json['id'],
      name: json['name'] as String?,
      phone: json['phone'] as String?,
      address: json['address'] as String?,
      createdAt: parsedCreatedAt,
      isActive: (json['isActive'] ?? json['is_active']) as bool?,
      screeningTarget: (json['screening_target'] ?? json['screeningTarget']) as int?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'phone': phone,
      'address': address,
      'createdAt': createdAt != null ? Timestamp.fromDate(createdAt!) : null,
      'created_at': createdAt?.toIso8601String(),
      'isActive': isActive,
      'is_active': isActive,
      'screening_target': screeningTarget,
      'screeningTarget': screeningTarget,
    };
  }
}
