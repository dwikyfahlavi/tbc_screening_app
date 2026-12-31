import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:tbc_screening_app/core/utils/responsive.dart';
import 'package:tbc_screening_app/presentation/widgets/custom_text_field_widget.dart';
import 'package:tbc_screening_app/presentation/widgets/responsive_container.dart';

import '../../data/datasources/firebase_service.dart';
import '../../data/models/screening_model.dart';
import '../cubit/screening_cubit.dart';
import '../cubit/screening_state.dart';

class ScreeningFormPage extends StatefulWidget {
  const ScreeningFormPage({super.key});

  @override
  State<ScreeningFormPage> createState() => _ScreeningFormPageState();
}

class _ScreeningFormPageState extends State<ScreeningFormPage> {
  final _formKey = GlobalKey<FormState>();
  late FirebaseService _firebaseService;
  String name = '';
  String email = '';
  String desa = '';
  String puskesmas = '';

  // Controllers for text fields
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _nikController = TextEditingController();
  final TextEditingController _addressController = TextEditingController();
  final TextEditingController _occupationController = TextEditingController();
  final TextEditingController _dobController = TextEditingController();
  final TextEditingController _phoneNumberController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _temperatureController = TextEditingController();
  final TextEditingController _bloodPressureController =
      TextEditingController();
  final TextEditingController _weightController = TextEditingController();
  final TextEditingController _heightController = TextEditingController();
  final TextEditingController _treatedTBCMedicineNameController =
      TextEditingController();
  final TextEditingController _otherSymptomsController =
      TextEditingController();

  DateTime? _selectedDateOfBirth;
  String? _selectedGender;
  bool _contactHistoryTBC = false;
  bool _contactHistoryTBCRO = false;
  bool _diagnosedBeforeTBC = false;
  bool _diagnosedBeforeTBCRO = false;
  bool _everTreatedTBC = false;
  bool _incompleteTBCtreatment = false;
  bool _malnutrition = false;
  bool _smokerPassiveSmoker = false;
  bool _diabetesHistory = false;
  bool _elderly = false;
  bool _pregnantWoman = false;

  // Symptom checkboxes
  bool _cough = false;
  bool _weightLoss = false;
  bool _unexplainedFever = false;
  bool _bodyWeakness = false;
  bool _nightSweats = false;
  bool _shortnessOfBreath = false;
  bool _swollenLymphNodes = false;

  String? _selectedParticipantType;
  int? _kontakTbValue;
  String? _ujiTuberkulinKey;
  int? _ujiTuberkulinValue;
  int? _giziValue;
  int? _demamValue;
  int? _batukKronikValue;
  int? _pembesaranKelenjarValue;
  String? _pembengkakanKey;
  int? _pembengkakanValue;
  int? _fotoToraksValue;
  StreamSubscription<DocumentSnapshot<Map<String, dynamic>>>? _userSubscription;

  @override
  void dispose() {
    _userSubscription?.cancel();
    _nameController.dispose();
    _nikController.dispose();
    _addressController.dispose();
    _occupationController.dispose();
    _dobController.dispose();
    _phoneNumberController.dispose();
    _emailController.dispose();
    _temperatureController.dispose();
    _bloodPressureController.dispose();
    _weightController.dispose();
    _heightController.dispose();
    _treatedTBCMedicineNameController.dispose();
    _otherSymptomsController.dispose();
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    _firebaseService = FirebaseService(
        firestore: FirebaseFirestore.instance, auth: FirebaseAuth.instance);
    _fetchScreeningData();
  }

  Future<void> _fetchScreeningData() async {
    try {
      _userSubscription?.cancel();
      _userSubscription =
          _firebaseService.getUserCollection().snapshots().listen((snapshot) {
        if (mounted) {
          setState(() {
            name = snapshot.data()?['name'] ?? '';
            email = snapshot.data()?['email'] ?? '';
            desa = snapshot.data()?['alamat'] ?? '';
            puskesmas = snapshot.data()?['puskesmas'] ?? '';
          });
        }
      });
    } catch (_) {}
  }

  Future<void> _selectDateOfBirth(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedDateOfBirth ?? DateTime.now(),
      firstDate: DateTime(1900),
      lastDate: DateTime.now(),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: Colors.teal,
              onPrimary: Colors.white,
              onSurface: Colors.black,
            ),
            textButtonTheme: TextButtonThemeData(
              style: TextButton.styleFrom(
                foregroundColor: Colors.teal,
              ),
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null && picked != _selectedDateOfBirth) {
      setState(() {
        _selectedDateOfBirth = picked;
        _dobController.text = DateFormat('dd-MM-yyyy').format(picked);
      });
    }
  }

  double _calculateBMI(double weight, double height) {
    if (height == 0) return 0.0;
    final double heightInMeters = height / 100;
    return weight / (heightInMeters * heightInMeters);
  }

  String _getBMICategoryMale(double bmi) {
    if (bmi < 18) return 'Kurus: < 18 Kg/m²';
    if (bmi >= 18 && bmi <= 25) return 'Normal: 18-25 Kg/m²';
    if (bmi > 25 && bmi <= 27) return 'Kegemukan: 25-27 Kg/m²';
    return 'Obesitas: > 27 Kg/m²';
  }

  String _getBMICategoryFemale(double bmi) {
    if (bmi < 17) return 'Kurus: < 17 Kg/m²';
    if (bmi >= 17 && bmi <= 23) return 'Normal: 17-23 Kg/m²';
    if (bmi > 23 && bmi <= 27) return 'Kegemukan: 23-27 Kg/m²';
    return 'Obesitas: > 27 Kg/m²';
  }

  /// Returns true if any TBC symptom is checked (adult symptoms).
  bool _hasSymptoms() {
    return _cough ||
        _weightLoss ||
        _unexplainedFever ||
        _bodyWeakness ||
        _nightSweats ||
        _shortnessOfBreath ||
        _swollenLymphNodes;
  }

  /// Returns true if the patient has any TBC contact history.
  bool _hasContact() {
    return _contactHistoryTBC || _contactHistoryTBCRO;
  }

  /// Determines the contact-based category:
  /// - "Kontak dengan Gejala": has contact AND has symptoms
  /// - "Kontak tanpa Gejala": has contact but NO symptoms
  /// - null: no contact history
  String? _contactCategory() {
    if (!_hasContact()) return null;
    return _hasSymptoms() ? 'Kontak dengan Gejala' : 'Kontak tanpa Gejala';
  }

  bool _isSuspectedTBC() {
    // For adults
    if (_selectedParticipantType == null ||
        _selectedParticipantType == 'Dewasa') {
      if (_cough) return true;
      if ((_contactHistoryTBC || _contactHistoryTBCRO) &&
          (_weightLoss ||
              _unexplainedFever ||
              _bodyWeakness ||
              _nightSweats ||
              _shortnessOfBreath ||
              _swollenLymphNodes)) {
        return true;
      }
      final bool hasRiskFactor = _diagnosedBeforeTBC ||
          _diagnosedBeforeTBCRO ||
          _everTreatedTBC ||
          _incompleteTBCtreatment ||
          _malnutrition ||
          _smokerPassiveSmoker ||
          _diabetesHistory ||
          _elderly;
      if (hasRiskFactor &&
          (_weightLoss ||
              _unexplainedFever ||
              _bodyWeakness ||
              _nightSweats ||
              _shortnessOfBreath ||
              _swollenLymphNodes)) {
        return true;
      }
      return false;
    }

    // For children (Anak)
    if (_selectedParticipantType == 'Anak') {
      int score = 0;
      if (_kontakTbValue != null) score += _kontakTbValue!;
      if (_ujiTuberkulinValue != null) score += _ujiTuberkulinValue!;
      if (_giziValue != null) score += _giziValue!;
      if (_demamValue != null) score += _demamValue!;
      if (_batukKronikValue != null) score += _batukKronikValue!;
      if (_pembesaranKelenjarValue != null) score += _pembesaranKelenjarValue!;
      if (_pembengkakanValue != null) score += _pembengkakanValue!;
      if (_fotoToraksValue != null) score += _fotoToraksValue!;
      // Max score is 13
      return score >= 6; // You can adjust the threshold as needed
    }

    return false;
  }

  /// Builds the status string, combining the TBC suspicion result with the
  /// contact-based category (Kontak dengan Gejala / Kontak tanpa Gejala).
  String _buildStatus() {
    final base = _isSuspectedTBC() ? 'Tersangka TBC' : 'Bukan TBC';
    final contact = _contactCategory();
    if (contact == null) return base;
    return '$base - $contact';
  }

  void _submitForm() {
    if (_formKey.currentState!.validate()) {
      _formKey.currentState!.save();

      final double weight = double.tryParse(_weightController.text) ?? 0.0;
      final double height = double.tryParse(_heightController.text) ?? 0.0;
      final double bmi = _calculateBMI(weight, height);

      final firebaseService = FirebaseService(
          firestore: FirebaseFirestore.instance, auth: FirebaseAuth.instance);
      final examinerId = firebaseService.userId;

      final screeningData = ScreeningModel(
        name: _nameController.text,
        nik: _nikController.text,
        address: _addressController.text,
        occupation: _occupationController.text,
        dateOfBirth: _selectedDateOfBirth!,
        gender: _selectedGender!,
        phoneNumber: _phoneNumberController.text,
        email: _emailController.text,
        temperature: double.parse(_temperatureController.text),
        bloodPressure: _bloodPressureController.text,
        weight: weight,
        height: height,
        bmi: bmi,
        bmiCategoryMale: _getBMICategoryMale(bmi),
        bmiCategoryFemale: _getBMICategoryFemale(bmi),
        contactHistoryTBC: _contactHistoryTBC,
        contactHistoryTBCRO: _contactHistoryTBCRO,
        diagnosedBeforeTBC: _diagnosedBeforeTBC,
        diagnosedBeforeTBCRO: _diagnosedBeforeTBCRO,
        everTreatedTBC: _everTreatedTBC,
        treatedTBCMedicineName:
            _treatedTBCMedicineNameController.text.isNotEmpty
                ? _treatedTBCMedicineNameController.text
                : null,
        incompleteTBCtreatment: _incompleteTBCtreatment,
        malnutrition: _malnutrition,
        smokerPassiveSmoker: _smokerPassiveSmoker,
        diabetesHistory: _diabetesHistory,
        elderly: _elderly,
        pregnantWoman: _pregnantWoman,
        cough: _cough,
        weightLoss: _weightLoss,
        unexplainedFever: _unexplainedFever,
        bodyWeakness: _bodyWeakness,
        nightSweats: _nightSweats,
        shortnessOfBreath: _shortnessOfBreath,
        swollenLymphNodes: _swollenLymphNodes,
        otherSymptoms: _otherSymptomsController.text.isNotEmpty
            ? _otherSymptomsController.text
            : null,
        suspectedTBC: _isSuspectedTBC(),
        screeningDate: DateTime.now(),
        examinerId: examinerId,
        examinerName: name,
        examinerEmail: email,
        desa: desa,
        puskesmas: puskesmas,
        status: _buildStatus(),
        participantType: _selectedParticipantType,
        kontakTbValue: _kontakTbValue,
        ujiTuberkulinValue: _ujiTuberkulinValue,
        giziValue: _giziValue,
        demamValue: _demamValue,
        batukKronikValue: _batukKronikValue,
        pembesaranKelenjarValue: _pembesaranKelenjarValue,
        pembengkakanValue: _pembengkakanValue,
        fotoToraksValue: _fotoToraksValue,
      );

      context.read<ScreeningCubit>().submitScreeningForm(screeningData);
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<ScreeningCubit, ScreeningState>(
      listener: (context, state) {
        if (state is ScreeningLoading) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Menyimpan data...')),
          );
        } else if (state is ScreeningSuccess) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Data berhasil disimpan!')),
          );
          _formKey.currentState?.reset();
          setState(() {
            _nameController.clear();
            _nikController.clear();
            _addressController.clear();
            _occupationController.clear();
            _dobController.clear();
            _phoneNumberController.clear();
            _emailController.clear();
            _temperatureController.clear();
            _bloodPressureController.clear();
            _weightController.clear();
            _heightController.clear();
            _treatedTBCMedicineNameController.clear();
            _otherSymptomsController.clear();

            _selectedDateOfBirth = null;
            _selectedGender = null;
            _contactHistoryTBC = false;
            _contactHistoryTBCRO = false;
            _diagnosedBeforeTBC = false;
            _diagnosedBeforeTBCRO = false;
            _everTreatedTBC = false;
            _incompleteTBCtreatment = false;
            _malnutrition = false;
            _smokerPassiveSmoker = false;
            _diabetesHistory = false;
            _elderly = false;
            _pregnantWoman = false;
            _cough = false;
            _weightLoss = false;
            _unexplainedFever = false;
            _bodyWeakness = false;
            _nightSweats = false;
            _shortnessOfBreath = false;
            _swollenLymphNodes = false;
            _kontakTbValue = null;
            _ujiTuberkulinKey = null;
            _ujiTuberkulinValue = null;
            _giziValue = null;
            _demamValue = null;
            _batukKronikValue = null;
            _pembesaranKelenjarValue = null;
            _pembengkakanKey = null;
            _pembengkakanValue = null;
            _fotoToraksValue = null;
          });
        } else if (state is ScreeningError) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Error: ${state.message}')),
          );
        }
      },
      child: Scaffold(
        backgroundColor: const Color(0xFFF6F8FA),
        appBar: AppBar(
          title: const Text(
            'Form Skrining TBC',
            style: TextStyle(fontWeight: FontWeight.bold, color: Colors.black),
          ),
          backgroundColor: Colors.transparent,
          foregroundColor: Colors.white,
          elevation: 0,
          flexibleSpace: const DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xFF2F6BFF), Color(0xFF00C2CB)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
          ),
        ),
        body: SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(
            Responsive.horizontalPadding(context),
            18,
            Responsive.horizontalPadding(context),
            24,
          ),
          child: ResponsiveContainer(
            maxWidth: Responsive.formMaxWidth,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () =>
                  FocusScope.of(context).unfocus(), // Dismiss keyboard on tap
              child: Form(
              key: _formKey,
              child: Column(
                children: [
                  const _FormIntroCard(),
                  const SizedBox(height: 16),
                  _sectionCard(
                    icon: Icons.person,
                    color: Colors.teal,
                    title: 'Identitas Diri Peserta',
                    child: Column(
                      children: [
                        ResponsiveTwoColumn(
                          children: [
                            CustomTextField(
                              controller: _nameController,
                              labelText: 'Nama',
                              prefixIcon: Icons.badge_outlined,
                              validator: (value) =>
                                  value!.isEmpty ? 'Nama harus diisi' : null,
                            ),
                            CustomTextField(
                              controller: _nikController,
                              labelText: 'NIK',
                              prefixIcon: Icons.credit_card_outlined,
                              hintText: '16 digit sesuai KTP',
                              keyboardType: TextInputType.number,
                              validator: (value) {
                                if (value == null || value.isEmpty) {
                                  return 'NIK harus diisi';
                                }
                                if (value.length != 16) {
                                  return 'NIK harus terdiri dari 16 digit';
                                }
                                return null;
                              },
                            ),
                          ],
                        ),
                        CustomTextField(
                          controller: _addressController,
                          labelText: 'Alamat',
                          prefixIcon: Icons.home_outlined,
                          maxLines: 3,
                        ),
                        ResponsiveTwoColumn(
                          children: [
                            CustomTextField(
                              controller: _occupationController,
                              labelText: 'Pekerjaan',
                              prefixIcon: Icons.work_outline,
                            ),
                            GestureDetector(
                              onTap: () => _selectDateOfBirth(context),
                              child: AbsorbPointer(
                                child: CustomTextField(
                                  controller: _dobController,
                                  labelText: 'Tanggal Lahir/Usia',
                                  prefixIcon: Icons.calendar_today_outlined,
                                  readOnly: true,
                                  validator: (value) => value!.isEmpty
                                      ? 'Tanggal Lahir harus diisi'
                                      : null,
                                ),
                              ),
                            ),
                          ],
                        ),
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 8.0),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text('Jenis Kelamin',
                                  style: TextStyle(
                                      fontSize: 15,
                                      fontWeight: FontWeight.w600)),
                              const SizedBox(height: 8),
                              Row(
                                children: [
                                  Expanded(
                                    child: _SelectableOption(
                                      label: 'Laki-Laki',
                                      icon: Icons.male_rounded,
                                      selected: _selectedGender == 'Laki-Laki',
                                      onTap: () => setState(
                                          () => _selectedGender = 'Laki-Laki'),
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: _SelectableOption(
                                      label: 'Wanita',
                                      icon: Icons.female_rounded,
                                      selected: _selectedGender == 'Wanita',
                                      onTap: () => setState(
                                          () => _selectedGender = 'Wanita'),
                                    ),
                                  ),
                                ],
                              ),
                              if (_selectedGender == null)
                                const Padding(
                                  padding: EdgeInsets.only(left: 4.0, top: 6),
                                  child: Text('Jenis kelamin harus dipilih',
                                      style: TextStyle(
                                          color: Colors.red, fontSize: 12)),
                                ),
                            ],
                          ),
                        ),
                        ResponsiveTwoColumn(
                          children: [
                            CustomTextField(
                              controller: _phoneNumberController,
                              labelText: 'No. HP',
                              prefixIcon: Icons.phone_outlined,
                              keyboardType: TextInputType.phone,
                            ),
                            CustomTextField(
                              controller: _emailController,
                              labelText: 'Email',
                              prefixIcon: Icons.email_outlined,
                              keyboardType: TextInputType.emailAddress,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  _sectionCard(
                    icon: Icons.monitor_heart,
                    color: Colors.orange,
                    title: 'Pemeriksaan BB, TB, dan Tekanan Darah',
                    child: Column(
                      children: [
                        ResponsiveTwoColumn(
                          children: [
                            CustomTextField(
                              controller: _temperatureController,
                              labelText: 'Suhu (°C)',
                              prefixIcon: Icons.thermostat_outlined,
                              keyboardType: TextInputType.number,
                              validator: (value) =>
                                  value!.isEmpty ? 'Suhu harus diisi' : null,
                            ),
                            CustomTextField(
                              controller: _bloodPressureController,
                              labelText: 'Tekanan Darah (MmHg)',
                              prefixIcon: Icons.favorite_outline,
                              validator: (value) => value!.isEmpty
                                  ? 'Tekanan Darah harus diisi'
                                  : null,
                            ),
                            CustomTextField(
                              controller: _weightController,
                              labelText: 'Berat Badan (Kg)',
                              prefixIcon: Icons.monitor_weight_outlined,
                              keyboardType: TextInputType.number,
                              validator: (value) => value!.isEmpty
                                  ? 'Berat Badan harus diisi'
                                  : null,
                            ),
                            CustomTextField(
                              controller: _heightController,
                              labelText: 'Tinggi Badan (Cm)',
                              prefixIcon: Icons.height_outlined,
                              keyboardType: TextInputType.number,
                              validator: (value) => value!.isEmpty
                                  ? 'Tinggi Badan harus diisi'
                                  : null,
                            ),
                          ],
                        ),
                        ValueListenableBuilder<TextEditingValue>(
                          valueListenable: _weightController,
                          builder: (context, weightValue, child) {
                            return ValueListenableBuilder<TextEditingValue>(
                              valueListenable: _heightController,
                              builder: (context, heightValue, child) {
                                final double weight =
                                    double.tryParse(weightValue.text) ?? 0.0;
                                final double height =
                                    double.tryParse(heightValue.text) ?? 0.0;
                                final double bmi =
                                    _calculateBMI(weight, height);
                                return Card(
                                  color: Colors.teal.shade50,
                                  margin:
                                      const EdgeInsets.symmetric(vertical: 10),
                                  child: Padding(
                                    padding: const EdgeInsets.all(12.0),
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                            'IMT: ${bmi.toStringAsFixed(2)} Kg/m²',
                                            style: const TextStyle(
                                                fontWeight: FontWeight.bold)),
                                        const SizedBox(height: 5),
                                        Text(
                                            'Untuk Laki-laki: ${_getBMICategoryMale(bmi)}'),
                                        Text(
                                            'Untuk Perempuan: ${_getBMICategoryFemale(bmi)}'),
                                      ],
                                    ),
                                  ),
                                );
                              },
                            );
                          },
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  // Pilihan: Dewasa atau Anak
                  Card(
                    elevation: 2,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16)),
                    margin: EdgeInsets.zero,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 18),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              CircleAvatar(
                                backgroundColor:
                                    Colors.indigo.withOpacity(0.15),
                                child: const Icon(Icons.groups_2_outlined,
                                    color: Colors.indigo),
                              ),
                              const SizedBox(width: 12),
                              const Text('Jenis Peserta',
                                  style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 17,
                                      color: Colors.indigo)),
                            ],
                          ),
                          const SizedBox(height: 14),
                          Row(
                            children: [
                              Expanded(
                                child: _SelectableOption(
                                  label: 'Dewasa',
                                  icon: Icons.person_rounded,
                                  selected:
                                      _selectedParticipantType == 'Dewasa',
                                  onTap: () => setState(() =>
                                      _selectedParticipantType = 'Dewasa'),
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: _SelectableOption(
                                  label: 'Anak',
                                  icon: Icons.child_care_rounded,
                                  selected: _selectedParticipantType == 'Anak',
                                  onTap: () => setState(
                                      () => _selectedParticipantType = 'Anak'),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  if (_selectedParticipantType == null ||
                      _selectedParticipantType == 'Dewasa') ...[
                    _sectionCard(
                      icon: Icons.group,
                      color: Colors.blue,
                      title: 'Pemeriksaan Kontak',
                      child: ResponsiveTwoColumn(
                        children: [
                          _modernCheckbox(
                              'Riwayat Kontak TBC', _contactHistoryTBC, (v) {
                            setState(() => _contactHistoryTBC = v ?? false);
                          }),
                          _modernCheckbox(
                              'Riwayat Kontak TBC RO', _contactHistoryTBCRO,
                              (v) {
                            setState(() => _contactHistoryTBCRO = v ?? false);
                          }),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    _sectionCard(
                      icon: Icons.warning_amber_rounded,
                      color: Colors.redAccent,
                      title: 'Faktor Risiko',
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          ResponsiveTwoColumn(
                            children: [
                              _modernCheckbox(
                                  'Pernah terdiagnosa TBC', _diagnosedBeforeTBC,
                                  (v) {
                                setState(
                                    () => _diagnosedBeforeTBC = v ?? false);
                              }),
                              _modernCheckbox('Pernah terdiagnosa TBC RO',
                                  _diagnosedBeforeTBCRO, (v) {
                                setState(
                                    () => _diagnosedBeforeTBCRO = v ?? false);
                              }),
                              _modernCheckbox(
                                  'Pernah berobat TBC', _everTreatedTBC, (v) {
                                setState(() => _everTreatedTBC = v ?? false);
                              }),
                              _modernCheckbox(
                                  'Pernah berobat TBC tapi tidak tuntas',
                                  _incompleteTBCtreatment, (v) {
                                setState(
                                    () => _incompleteTBCtreatment = v ?? false);
                              }),
                              _modernCheckbox('Malnutrisi', _malnutrition, (v) {
                                setState(() => _malnutrition = v ?? false);
                              }),
                              _modernCheckbox(
                                  'Merokok/Perokok Pasif', _smokerPassiveSmoker,
                                  (v) {
                                setState(
                                    () => _smokerPassiveSmoker = v ?? false);
                              }),
                              _modernCheckbox(
                                  'Riwayat DM/Kencing Manis', _diabetesHistory,
                                  (v) {
                                setState(() => _diabetesHistory = v ?? false);
                              }),
                              _modernCheckbox('Lansia > 60 tahun', _elderly,
                                  (v) {
                                setState(() => _elderly = v ?? false);
                              }),
                              _modernCheckbox('Ibu Hamil*', _pregnantWoman,
                                  (v) {
                                setState(() => _pregnantWoman = v ?? false);
                              }),
                            ],
                          ),
                          if (_everTreatedTBC)
                            CustomTextField(
                              controller: _treatedTBCMedicineNameController,
                              labelText: 'Nama Obat TBC yang Pernah Dikonsumsi',
                            ),
                          const Padding(
                            padding: EdgeInsets.only(left: 8.0, bottom: 8.0),
                            child: Text(
                              '*Tidak direkomendasikan untuk pemeriksaan foto toraks',
                              style: TextStyle(
                                  fontSize: 12, fontStyle: FontStyle.italic),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    _sectionCard(
                      icon: Icons.sick,
                      color: Colors.purple,
                      title: 'Skrining Gejala',
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('Gejala Utama',
                              style: TextStyle(fontWeight: FontWeight.w600)),
                          _modernCheckbox(
                              'Batuk (semua bentuk batuk tanpa melihat durasi)',
                              _cough, (v) {
                            setState(() => _cough = v ?? false);
                          }),
                          const SizedBox(height: 10),
                          const Text('Gejala Tambahan',
                              style: TextStyle(fontWeight: FontWeight.w600)),
                          ResponsiveTwoColumn(
                            children: [
                              _modernCheckbox(
                                  'BB turun tanpa penyebab jelas/BB tidak naik/nafsu makan turun',
                                  _weightLoss, (v) {
                                setState(() => _weightLoss = v ?? false);
                              }),
                              _modernCheckbox(
                                  'Demam yang tidak diketahui penyebabnya',
                                  _unexplainedFever, (v) {
                                setState(() => _unexplainedFever = v ?? false);
                              }),
                              _modernCheckbox('Badan lemas/lesu', _bodyWeakness,
                                  (v) {
                                setState(() => _bodyWeakness = v ?? false);
                              }),
                              _modernCheckbox(
                                  'Berkeringat malam hari tanpa kegiatan',
                                  _nightSweats, (v) {
                                setState(() => _nightSweats = v ?? false);
                              }),
                              _modernCheckbox('Sesak napas tanpa nyeri dada',
                                  _shortnessOfBreath, (v) {
                                setState(() => _shortnessOfBreath = v ?? false);
                              }),
                              _modernCheckbox(
                                  'Ada pembesaran getah bening di leher atau diketiak',
                                  _swollenLymphNodes, (v) {
                                setState(() => _swollenLymphNodes = v ?? false);
                              }),
                            ],
                          ),
                          CustomTextField(
                            controller: _otherSymptomsController,
                            labelText: 'Lainnya (sebutkan)',
                          ),
                        ],
                      ),
                    ),
                  ] else if (_selectedParticipantType == 'Anak') ...[
                    _sectionCard(
                      icon: Icons.child_care,
                      color: Colors.blue,
                      title: 'Pemeriksaan Kontak TB Anak',
                      child: ResponsiveTwoColumn(
                        spacing: 16,
                        runSpacing: 12,
                        children: [
                          _modernDropdown<int>(
                            label: 'Kontak TB',
                            value: _kontakTbValue,
                            items: const [
                              DropdownMenuItem(
                                  value: 0, child: Text('Tidak Jelas')),
                              DropdownMenuItem(
                                  value: 2,
                                  child: Text(
                                      'Laporan Keluarga BTA (-) / BTA (+) tidak jelas / tidak diketahui')),
                              DropdownMenuItem(
                                  value: 3, child: Text('BTA (+)')),
                            ],
                            onChanged: (val) =>
                                setState(() => _kontakTbValue = val),
                          ),
                          _modernDropdown<String>(
                            label: 'Uji Tuberkulin',
                            value: _ujiTuberkulinKey,
                            items: const [
                              DropdownMenuItem(
                                  value: 'negatif', child: Text('Negatif')),
                              DropdownMenuItem(
                                  value: 'belum_diuji',
                                  child: Text('Belum Diuji')),
                              DropdownMenuItem(
                                  value: 'positif',
                                  child: Text(
                                      'Positif >= 10 mm atau >= 5 mm pada imunokompromais')),
                            ],
                            onChanged: (val) => setState(() {
                              _ujiTuberkulinKey = val;
                              _ujiTuberkulinValue = switch (val) {
                                'negatif' => 0,
                                'belum_diuji' => 3,
                                'positif' => 3,
                                _ => null,
                              };
                            }),
                          ),
                          _modernDropdown<int>(
                            label: 'Berat Badan/Keadaan Gizi',
                            value: _giziValue,
                            items: const [
                              DropdownMenuItem(value: 0, child: Text('Normal')),
                              DropdownMenuItem(
                                  value: 1,
                                  child: Text('BB/TB < 90% atau BB/U < 80%')),
                              DropdownMenuItem(
                                  value: 2,
                                  child: Text(
                                      'Klinis Gizi Buruk atau BB/TB < 70% atau BB/U < 60%')),
                            ],
                            onChanged: (val) =>
                                setState(() => _giziValue = val),
                          ),
                          _modernDropdown<int>(
                            label: 'Demam yang tidak diketahui penyebabnya',
                            value: _demamValue,
                            items: const [
                              DropdownMenuItem(
                                  value: 0, child: Text('Tidak Ada')),
                              DropdownMenuItem(
                                  value: 1, child: Text('>= 2 minggu')),
                            ],
                            onChanged: (val) =>
                                setState(() => _demamValue = val),
                          ),
                          _modernDropdown<int>(
                            label: 'Batuk kronik',
                            value: _batukKronikValue,
                            items: const [
                              DropdownMenuItem(
                                  value: 0, child: Text('Tidak Ada')),
                              DropdownMenuItem(
                                  value: 1, child: Text('>= 3 minggu')),
                            ],
                            onChanged: (val) =>
                                setState(() => _batukKronikValue = val),
                          ),
                          _modernDropdown<int>(
                            label:
                                'Pembesaran Kelenjar Getah limfe kolli, aksilla, atau inguinalis',
                            value: _pembesaranKelenjarValue,
                            items: const [
                              DropdownMenuItem(
                                  value: 0, child: Text('Tidak Ada')),
                              DropdownMenuItem(
                                  value: 1, child: Text('Sulit dinilai')),
                              DropdownMenuItem(
                                  value: 2, child: Text('>= 3 minggu')),
                            ],
                            onChanged: (val) =>
                                setState(() => _pembesaranKelenjarValue = val),
                          ),
                          _modernDropdown<String>(
                            label:
                                'Pembengkakan tulang/sendi/panggul/lutut/falang',
                            value: _pembengkakanKey,
                            items: const [
                              DropdownMenuItem(
                                  value: 'tidak_ada', child: Text('Tidak Ada')),
                              DropdownMenuItem(
                                  value: 'sulit_dinilai',
                                  child: Text('Sulit dinilai')),
                              DropdownMenuItem(
                                  value: 'ada',
                                  child: Text('Ada pembengkakan')),
                            ],
                            onChanged: (val) => setState(() {
                              _pembengkakanKey = val;
                              _pembengkakanValue = switch (val) {
                                'tidak_ada' => 0,
                                'sulit_dinilai' => 1,
                                'ada' => 1,
                                _ => null,
                              };
                            }),
                          ),
                          _modernDropdown<int>(
                            label: 'Foto toraks',
                            value: _fotoToraksValue,
                            items: const [
                              DropdownMenuItem(
                                  value: 0,
                                  child: Text('Normal/kelainan tidak jelas')),
                              DropdownMenuItem(
                                  value: 1, child: Text('Belum dilakukan')),
                              DropdownMenuItem(
                                  value: 2,
                                  child:
                                      Text('Gambaran sugestif (mendukung) TB')),
                            ],
                            onChanged: (val) =>
                                setState(() => _fotoToraksValue = val),
                          ),
                        ],
                      ),
                    ),
                  ],
                  const SizedBox(height: 18),
                  Builder(
                    builder: (context) {
                      final bool suspected = _isSuspectedTBC();
                      final Color color = suspected ? Colors.red : Colors.green;
                      final String? contactCategory = _contactCategory();
                      final bool hasSymptoms = _hasSymptoms();
                      final Color contactColor =
                          hasSymptoms ? Colors.deepOrange : Colors.teal;
                      return Container(
                        width: double.infinity,
                        decoration: BoxDecoration(
                          color: color.withOpacity(0.08),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: color.withOpacity(0.35)),
                        ),
                        padding: const EdgeInsets.symmetric(
                            vertical: 18, horizontal: 18),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                CircleAvatar(
                                  radius: 26,
                                  backgroundColor: color.withOpacity(0.15),
                                  child: Icon(
                                    suspected
                                        ? Icons.warning_amber_rounded
                                        : Icons.verified_rounded,
                                    color: color,
                                    size: 30,
                                  ),
                                ),
                                const SizedBox(width: 16),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      const Text(
                                        'Hasil Penilaian',
                                        style: TextStyle(
                                            fontSize: 13,
                                            color: Colors.black54),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        suspected
                                            ? 'TERDUGA TBC'
                                            : 'BUKAN TERDUGA TBC',
                                        style: TextStyle(
                                          fontSize: 18,
                                          fontWeight: FontWeight.bold,
                                          color: color,
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        suspected
                                            ? 'Disarankan untuk pemeriksaan lanjutan.'
                                            : 'Tidak ditemukan indikasi terduga TBC.',
                                        style: const TextStyle(
                                            fontSize: 12,
                                            color: Colors.black54),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            if (contactCategory != null) ...[
                              const SizedBox(height: 14),
                              Container(
                                width: double.infinity,
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 14, vertical: 12),
                                decoration: BoxDecoration(
                                  color: contactColor.withOpacity(0.10),
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(
                                      color: contactColor.withOpacity(0.4)),
                                ),
                                child: Row(
                                  children: [
                                    Icon(
                                      hasSymptoms
                                          ? Icons.coronavirus_rounded
                                          : Icons.people_outline_rounded,
                                      color: contactColor,
                                      size: 26,
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          const Text(
                                            'Kategori Kontak',
                                            style: TextStyle(
                                                fontSize: 12,
                                                color: Colors.black54),
                                          ),
                                          const SizedBox(height: 2),
                                          Text(
                                            contactCategory.toUpperCase(),
                                            style: TextStyle(
                                              fontSize: 15,
                                              fontWeight: FontWeight.bold,
                                              letterSpacing: 0.3,
                                              color: contactColor,
                                            ),
                                          ),
                                          const SizedBox(height: 2),
                                          Text(
                                            hasSymptoms
                                                ? 'Memiliki riwayat kontak TBC dan menunjukkan gejala.'
                                                : 'Memiliki riwayat kontak TBC namun tanpa gejala.',
                                            style: const TextStyle(
                                                fontSize: 11.5,
                                                color: Colors.black54),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ],
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 24),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      icon: const Icon(Icons.save_alt_rounded),
                      label: const Text('Simpan Data Skrining',
                          style: TextStyle(fontSize: 18)),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.blueAccent,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        elevation: 2,
                      ),
                      onPressed: _submitForm,
                    ),
                  ),
                  const SizedBox(height: 24),
                ],
              ),
            ),
          ),
          ),
        ),
      ),
    );
  }

  Widget _sectionCard({
    required IconData icon,
    required Color color,
    required String title,
    required Widget child,
  }) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  backgroundColor: color.withOpacity(0.15),
                  child: Icon(icon, color: color),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    title,
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 17,
                      color: color,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            child,
          ],
        ),
      ),
    );
  }

  Widget _modernCheckbox(
      String title, bool value, ValueChanged<bool?> onChanged) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2.0),
      child: CheckboxListTile(
        title: Text(title, style: const TextStyle(fontSize: 15)),
        value: value,
        onChanged: onChanged,
        activeColor: Colors.teal,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        controlAffinity: ListTileControlAffinity.leading,
        contentPadding: const EdgeInsets.symmetric(horizontal: 0),
        dense: true,
      ),
    );
  }

  Widget _modernDropdown<T>({
    required String label,
    required T? value,
    required List<DropdownMenuItem<T>> items,
    required ValueChanged<T?> onChanged,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontWeight: FontWeight.w600,
              fontSize: 15,
            ),
          ),
          const SizedBox(height: 6),
          Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: Colors.teal.shade100,
                width: 1.2,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.teal.withOpacity(0.05),
                  blurRadius: 4,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: DropdownButtonFormField<T>(
              value: value,
              items: items,
              onChanged: onChanged,
              decoration: const InputDecoration(
                border: InputBorder.none,
                contentPadding:
                    EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              ),
              icon:
                  const Icon(Icons.arrow_drop_down_rounded, color: Colors.teal),
              dropdownColor: Colors.white,
              style: const TextStyle(fontSize: 15, color: Colors.black87),
              isExpanded: true,
            ),
          ),
        ],
      ),
    );
  }
}

// Informative header shown at the top of the screening form
class _FormIntroCard extends StatelessWidget {
  const _FormIntroCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF2F6BFF), Color(0xFF00C2CB)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF2F6BFF).withOpacity(0.25),
            blurRadius: 16,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: const Row(
        children: [
          CircleAvatar(
            radius: 26,
            backgroundColor: Colors.white24,
            child: Icon(Icons.health_and_safety_outlined,
                color: Colors.white, size: 30),
          ),
          SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Skrining TBC',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 18,
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  'Lengkapi data di bawah dengan teliti. Hasil penilaian akan muncul otomatis di bagian bawah.',
                  style: TextStyle(color: Colors.white, fontSize: 12.5),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// Modern selectable option used for gender and participant type
class _SelectableOption extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  const _SelectableOption({
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    const Color accent = Color(0xFF2F6BFF);
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 12),
        decoration: BoxDecoration(
          color: selected ? accent.withOpacity(0.10) : const Color(0xFFF3F5F9),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: selected ? accent : Colors.grey.shade200,
            width: selected ? 1.6 : 1,
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon,
                size: 20, color: selected ? accent : Colors.blueGrey.shade400),
            const SizedBox(width: 8),
            Flexible(
              child: Text(
                label,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: selected ? FontWeight.bold : FontWeight.w500,
                  color: selected ? accent : Colors.blueGrey.shade600,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
