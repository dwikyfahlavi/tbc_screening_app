// data/models/screening_model.dart
import 'package:equatable/equatable.dart';

class ScreeningModel extends Equatable {
  final String? id;
  final String name;
  final String nik;
  final String address;
  final String occupation;
  final DateTime dateOfBirth;
  final String gender;
  final String phoneNumber;
  final String email;
  final double temperature;
  final String bloodPressure;
  final double weight;
  final double height;
  final double bmi;
  final String bmiCategoryMale;
  final String bmiCategoryFemale;
  final bool contactHistoryTBC;
  final bool contactHistoryTBCRO;
  final bool diagnosedBeforeTBC;
  final bool diagnosedBeforeTBCRO;
  final bool everTreatedTBC;
  final String? treatedTBCMedicineName;
  final bool incompleteTBCtreatment;
  final bool malnutrition;
  final bool smokerPassiveSmoker;
  final bool diabetesHistory;
  final bool elderly;
  final bool pregnantWoman;
  final bool cough;
  final bool weightLoss;
  final bool unexplainedFever;
  final bool bodyWeakness;
  final bool nightSweats;
  final bool shortnessOfBreath;
  final bool swollenLymphNodes;
  final String? otherSymptoms;
  final bool suspectedTBC;
  final DateTime screeningDate;
  final String examinerId;
  final String examinerName;
  final String examinerEmail;
  final String desa;
  final String? puskesmas;
  final String status;

  // Children-specific properties
  final String? participantType;
  final int? kontakTbValue;
  final int? ujiTuberkulinValue;
  final int? giziValue;
  final int? demamValue;
  final int? batukKronikValue;
  final int? pembesaranKelenjarValue;
  final int? pembengkakanValue;
  final int? fotoToraksValue;

  const ScreeningModel({
    this.id,
    required this.name,
    required this.nik,
    required this.address,
    required this.occupation,
    required this.dateOfBirth,
    required this.gender,
    required this.phoneNumber,
    required this.email,
    required this.temperature,
    required this.bloodPressure,
    required this.weight,
    required this.height,
    required this.bmi,
    required this.bmiCategoryMale,
    required this.bmiCategoryFemale,
    required this.contactHistoryTBC,
    required this.contactHistoryTBCRO,
    required this.diagnosedBeforeTBC,
    required this.diagnosedBeforeTBCRO,
    required this.everTreatedTBC,
    this.treatedTBCMedicineName,
    required this.incompleteTBCtreatment,
    required this.malnutrition,
    required this.smokerPassiveSmoker,
    required this.diabetesHistory,
    required this.elderly,
    required this.pregnantWoman,
    required this.cough,
    required this.weightLoss,
    required this.unexplainedFever,
    required this.bodyWeakness,
    required this.nightSweats,
    required this.shortnessOfBreath,
    required this.swollenLymphNodes,
    this.otherSymptoms,
    required this.suspectedTBC,
    required this.screeningDate,
    required this.examinerId,
    required this.examinerName,
    required this.examinerEmail,
    required this.desa,
    this.puskesmas,
    required this.status,
    // Children-specific
    this.participantType,
    this.kontakTbValue,
    this.ujiTuberkulinValue,
    this.giziValue,
    this.demamValue,
    this.batukKronikValue,
    this.pembesaranKelenjarValue,
    this.pembengkakanValue,
    this.fotoToraksValue,
  });

  factory ScreeningModel.fromJson(Map<String, dynamic> json, String id) {
    return ScreeningModel(
      id: id,
      name: json['name'] as String,
      nik: json['nik'] as String,
      address: json['address'] as String,
      occupation: json['occupation'] as String,
      dateOfBirth: DateTime.parse(json['dateOfBirth'] as String),
      gender: json['gender'] as String,
      phoneNumber: json['phoneNumber'] as String,
      email: json['email'] as String,
      temperature: (json['temperature'] as num).toDouble(),
      bloodPressure: json['bloodPressure'] as String,
      weight: (json['weight'] as num).toDouble(),
      height: (json['height'] as num).toDouble(),
      bmi: (json['bmi'] as num).toDouble(),
      bmiCategoryMale: json['bmiCategoryMale'] as String,
      bmiCategoryFemale: json['bmiCategoryFemale'] as String,
      contactHistoryTBC: json['contactHistoryTBC'] as bool,
      contactHistoryTBCRO: json['contactHistoryTBCRO'] as bool,
      diagnosedBeforeTBC: json['diagnosedBeforeTBC'] as bool,
      diagnosedBeforeTBCRO: json['diagnosedBeforeTBCRO'] as bool,
      everTreatedTBC: json['everTreatedTBC'] as bool,
      treatedTBCMedicineName: json['treatedTBCMedicineName'] as String?,
      incompleteTBCtreatment: json['incompleteTBCtreatment'] as bool,
      malnutrition: json['malnutrition'] as bool,
      smokerPassiveSmoker: json['smokerPassiveSmoker'] as bool,
      diabetesHistory: json['diabetesHistory'] as bool,
      elderly: json['elderly'] as bool,
      pregnantWoman: json['pregnantWoman'] as bool,
      cough: json['cough'] as bool,
      weightLoss: json['weightLoss'] as bool,
      unexplainedFever: json['unexplainedFever'] as bool,
      bodyWeakness: json['bodyWeakness'] as bool,
      nightSweats: json['nightSweats'] as bool,
      shortnessOfBreath: json['shortnessOfBreath'] as bool,
      swollenLymphNodes: json['swollenLymphNodes'] as bool,
      otherSymptoms: json['otherSymptoms'] as String?,
      suspectedTBC: json['suspectedTBC'] as bool,
      screeningDate: DateTime.parse(json['screeningDate'] as String),
      examinerId: json['examinerId'] as String,
      examinerName: json['examinerName'] as String,
      examinerEmail: json['examinerEmail'] as String,
      desa: json['desa'] as String,
      puskesmas: json['puskesmas'] as String?,
      status: json['status'] as String,
      // Children-specific
      participantType: json['participantType'] as String?,
      kontakTbValue: json['kontakTbValue'] as int?,
      ujiTuberkulinValue: json['ujiTuberkulinValue'] as int?,
      giziValue: json['giziValue'] as int?,
      demamValue: json['demamValue'] as int?,
      batukKronikValue: json['batukKronikValue'] as int?,
      pembesaranKelenjarValue: json['pembesaranKelenjarValue'] as int?,
      pembengkakanValue: json['pembengkakanValue'] as int?,
      fotoToraksValue: json['fotoToraksValue'] as int?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'nik': nik,
      'address': address,
      'occupation': occupation,
      'dateOfBirth': dateOfBirth.toIso8601String(),
      'gender': gender,
      'phoneNumber': phoneNumber,
      'email': email,
      'temperature': temperature,
      'bloodPressure': bloodPressure,
      'weight': weight,
      'height': height,
      'bmi': bmi,
      'bmiCategoryMale': bmiCategoryMale,
      'bmiCategoryFemale': bmiCategoryFemale,
      'contactHistoryTBC': contactHistoryTBC,
      'contactHistoryTBCRO': contactHistoryTBCRO,
      'diagnosedBeforeTBC': diagnosedBeforeTBC,
      'diagnosedBeforeTBCRO': diagnosedBeforeTBCRO,
      'everTreatedTBC': everTreatedTBC,
      'treatedTBCMedicineName': treatedTBCMedicineName,
      'incompleteTBCtreatment': incompleteTBCtreatment,
      'malnutrition': malnutrition,
      'smokerPassiveSmoker': smokerPassiveSmoker,
      'diabetesHistory': diabetesHistory,
      'elderly': elderly,
      'pregnantWoman': pregnantWoman,
      'cough': cough,
      'weightLoss': weightLoss,
      'unexplainedFever': unexplainedFever,
      'bodyWeakness': bodyWeakness,
      'nightSweats': nightSweats,
      'shortnessOfBreath': shortnessOfBreath,
      'swollenLymphNodes': swollenLymphNodes,
      'otherSymptoms': otherSymptoms,
      'suspectedTBC': suspectedTBC,
      'screeningDate': screeningDate.toIso8601String(),
      'examinerId': examinerId,
      'examinerName': examinerName,
      'examinerEmail': examinerEmail,
      'desa': desa,
      'puskesmas': puskesmas,
      'status': status,
      // Children-specific
      'participantType': participantType,
      'kontakTbValue': kontakTbValue,
      'ujiTuberkulinValue': ujiTuberkulinValue,
      'giziValue': giziValue,
      'demamValue': demamValue,
      'batukKronikValue': batukKronikValue,
      'pembesaranKelenjarValue': pembesaranKelenjarValue,
      'pembengkakanValue': pembengkakanValue,
      'fotoToraksValue': fotoToraksValue,
    };
  }

  @override
  List<Object?> get props => [
        id,
        name,
        nik,
        address,
        occupation,
        dateOfBirth,
        gender,
        phoneNumber,
        email,
        temperature,
        bloodPressure,
        weight,
        height,
        bmi,
        bmiCategoryMale,
        bmiCategoryFemale,
        contactHistoryTBC,
        contactHistoryTBCRO,
        diagnosedBeforeTBC,
        diagnosedBeforeTBCRO,
        everTreatedTBC,
        treatedTBCMedicineName,
        incompleteTBCtreatment,
        malnutrition,
        smokerPassiveSmoker,
        diabetesHistory,
        elderly,
        pregnantWoman,
        cough,
        weightLoss,
        unexplainedFever,
        bodyWeakness,
        nightSweats,
        shortnessOfBreath,
        swollenLymphNodes,
        otherSymptoms,
        suspectedTBC,
        screeningDate,
        examinerId,
        examinerName,
        examinerEmail,
        desa,
        puskesmas,
        status,
        // Children-specific
        participantType,
        kontakTbValue,
        ujiTuberkulinValue,
        giziValue,
        demamValue,
        batukKronikValue,
        pembesaranKelenjarValue,
        pembengkakanValue,
        fotoToraksValue,
      ];
}
