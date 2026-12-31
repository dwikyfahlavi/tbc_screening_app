import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:tbc_screening_app/core/utils/responsive.dart';
import 'package:tbc_screening_app/core/utils/screening_calculator.dart';
import 'package:tbc_screening_app/data/models/screening_model.dart';
import 'package:tbc_screening_app/presentation/cubit/dashboard/dashboard_cubit.dart';
import 'package:tbc_screening_app/presentation/cubit/screening_cubit.dart';
import 'package:tbc_screening_app/presentation/cubit/screening_state.dart';
import 'package:tbc_screening_app/presentation/widgets/custom_text_field_widget.dart';
import 'package:tbc_screening_app/presentation/widgets/responsive_container.dart';
import 'package:tbc_screening_app/presentation/widgets/screening_form/screening_form_widgets.dart';

class ScreeningFormPage extends StatefulWidget {
  const ScreeningFormPage({super.key});

  @override
  State<ScreeningFormPage> createState() => _ScreeningFormPageState();
}

class _ScreeningFormPageState extends State<ScreeningFormPage> {
  final _formKey = GlobalKey<FormState>();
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
  StreamSubscription<Map<String, dynamic>?>? _userSubscription;
  int _pendingSyncCount = 0;
  Map<String, dynamic>? _savedDraft;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _subscribeToUserProfile();
      _loadLocalOfflineState();
    });
  }

  Future<void> _loadLocalOfflineState() async {
    final cubit = context.read<ScreeningCubit>();
    final pending = await cubit.getPendingCount();
    final draft = await cubit.loadDraft();
    if (!mounted) return;
    setState(() {
      _pendingSyncCount = pending;
      _savedDraft = draft;
    });
  }

  Future<void> _saveCurrentDraft() async {
    final draft = <String, dynamic>{
      'name': _nameController.text,
      'nik': _nikController.text,
      'address': _addressController.text,
      'occupation': _occupationController.text,
      'dob': _selectedDateOfBirth?.toIso8601String(),
      'dobText': _dobController.text,
      'gender': _selectedGender,
      'phone': _phoneNumberController.text,
      'email': _emailController.text,
      'temperature': _temperatureController.text,
      'bloodPressure': _bloodPressureController.text,
      'weight': _weightController.text,
      'height': _heightController.text,
      'treatedMedicine': _treatedTBCMedicineNameController.text,
      'otherSymptoms': _otherSymptomsController.text,
      'contactHistoryTBC': _contactHistoryTBC,
      'contactHistoryTBCRO': _contactHistoryTBCRO,
      'diagnosedBeforeTBC': _diagnosedBeforeTBC,
      'diagnosedBeforeTBCRO': _diagnosedBeforeTBCRO,
      'everTreatedTBC': _everTreatedTBC,
      'incompleteTBCtreatment': _incompleteTBCtreatment,
      'malnutrition': _malnutrition,
      'smokerPassiveSmoker': _smokerPassiveSmoker,
      'diabetesHistory': _diabetesHistory,
      'elderly': _elderly,
      'pregnantWoman': _pregnantWoman,
      'cough': _cough,
      'weightLoss': _weightLoss,
      'unexplainedFever': _unexplainedFever,
      'bodyWeakness': _bodyWeakness,
      'nightSweats': _nightSweats,
      'shortnessOfBreath': _shortnessOfBreath,
      'swollenLymphNodes': _swollenLymphNodes,
      'participantType': _selectedParticipantType,
      'kontakTbValue': _kontakTbValue,
      'ujiTuberkulinKey': _ujiTuberkulinKey,
      'ujiTuberkulinValue': _ujiTuberkulinValue,
      'giziValue': _giziValue,
      'demamValue': _demamValue,
      'batukKronikValue': _batukKronikValue,
      'pembesaranKelenjarValue': _pembesaranKelenjarValue,
      'pembengkakanKey': _pembengkakanKey,
      'pembengkakanValue': _pembengkakanValue,
      'fotoToraksValue': _fotoToraksValue,
    };
    await context.read<ScreeningCubit>().saveDraft(draft);
    if (!mounted) return;
    setState(() => _savedDraft = draft);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Draf disimpan secara lokal')),
    );
  }

  void _restoreDraft(Map<String, dynamic> draft) {
    setState(() {
      _nameController.text = (draft['name'] as String?) ?? '';
      _nikController.text = (draft['nik'] as String?) ?? '';
      _addressController.text = (draft['address'] as String?) ?? '';
      _occupationController.text = (draft['occupation'] as String?) ?? '';
      final rawDob = draft['dob'] as String?;
      _selectedDateOfBirth =
          rawDob != null ? DateTime.tryParse(rawDob) : null;
      _dobController.text = (draft['dobText'] as String?) ?? '';
      _selectedGender = draft['gender'] as String?;
      _phoneNumberController.text = (draft['phone'] as String?) ?? '';
      _emailController.text = (draft['email'] as String?) ?? '';
      _temperatureController.text = (draft['temperature'] as String?) ?? '';
      _bloodPressureController.text =
          (draft['bloodPressure'] as String?) ?? '';
      _weightController.text = (draft['weight'] as String?) ?? '';
      _heightController.text = (draft['height'] as String?) ?? '';
      _treatedTBCMedicineNameController.text =
          (draft['treatedMedicine'] as String?) ?? '';
      _otherSymptomsController.text =
          (draft['otherSymptoms'] as String?) ?? '';
      _contactHistoryTBC = draft['contactHistoryTBC'] == true;
      _contactHistoryTBCRO = draft['contactHistoryTBCRO'] == true;
      _diagnosedBeforeTBC = draft['diagnosedBeforeTBC'] == true;
      _diagnosedBeforeTBCRO = draft['diagnosedBeforeTBCRO'] == true;
      _everTreatedTBC = draft['everTreatedTBC'] == true;
      _incompleteTBCtreatment = draft['incompleteTBCtreatment'] == true;
      _malnutrition = draft['malnutrition'] == true;
      _smokerPassiveSmoker = draft['smokerPassiveSmoker'] == true;
      _diabetesHistory = draft['diabetesHistory'] == true;
      _elderly = draft['elderly'] == true;
      _pregnantWoman = draft['pregnantWoman'] == true;
      _cough = draft['cough'] == true;
      _weightLoss = draft['weightLoss'] == true;
      _unexplainedFever = draft['unexplainedFever'] == true;
      _bodyWeakness = draft['bodyWeakness'] == true;
      _nightSweats = draft['nightSweats'] == true;
      _shortnessOfBreath = draft['shortnessOfBreath'] == true;
      _swollenLymphNodes = draft['swollenLymphNodes'] == true;
      _selectedParticipantType = draft['participantType'] as String?;
      _kontakTbValue = draft['kontakTbValue'] as int?;
      _ujiTuberkulinKey = draft['ujiTuberkulinKey'] as String?;
      _ujiTuberkulinValue = draft['ujiTuberkulinValue'] as int?;
      _giziValue = draft['giziValue'] as int?;
      _demamValue = draft['demamValue'] as int?;
      _batukKronikValue = draft['batukKronikValue'] as int?;
      _pembesaranKelenjarValue = draft['pembesaranKelenjarValue'] as int?;
      _pembengkakanKey = draft['pembengkakanKey'] as String?;
      _pembengkakanValue = draft['pembengkakanValue'] as int?;
      _fotoToraksValue = draft['fotoToraksValue'] as int?;
      _savedDraft = null;
    });
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Draf berhasil dipulihkan')),
    );
  }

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

  void _subscribeToUserProfile() {
    try {
      _userSubscription?.cancel();
      _userSubscription = context
          .read<ScreeningCubit>()
          .watchCurrentUserProfile()
          .listen((data) {
        if (!mounted || data == null) return;
        setState(() {
          name = (data['name'] as String?) ?? '';
          email = (data['email'] as String?) ?? '';
          desa = (data['alamat'] as String?) ?? '';
          puskesmas = (data['puskesmas'] as String?) ?? '';
        });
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
              style: TextButton.styleFrom(foregroundColor: Colors.teal),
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

  bool _hasSymptoms() => ScreeningCalculator.hasAdultSymptoms(
        cough: _cough,
        weightLoss: _weightLoss,
        unexplainedFever: _unexplainedFever,
        bodyWeakness: _bodyWeakness,
        nightSweats: _nightSweats,
        shortnessOfBreath: _shortnessOfBreath,
        swollenLymphNodes: _swollenLymphNodes,
      );

  String? _contactCategory() => ScreeningCalculator.contactCategory(
        contactHistoryTBC: _contactHistoryTBC,
        contactHistoryTBCRO: _contactHistoryTBCRO,
        hasSymptoms: _hasSymptoms(),
      );

  bool _isSuspectedTBC() {
    if (_selectedParticipantType == 'Anak') {
      return ScreeningCalculator.isSuspectedPediatric(
        kontakTb: _kontakTbValue,
        ujiTuberkulin: _ujiTuberkulinValue,
        gizi: _giziValue,
        demam: _demamValue,
        batukKronik: _batukKronikValue,
        pembesaranKelenjar: _pembesaranKelenjarValue,
        pembengkakan: _pembengkakanValue,
        fotoToraks: _fotoToraksValue,
      );
    }

    return ScreeningCalculator.isSuspectedAdult(
      cough: _cough,
      contactHistoryTBC: _contactHistoryTBC,
      contactHistoryTBCRO: _contactHistoryTBCRO,
      diagnosedBeforeTBC: _diagnosedBeforeTBC,
      diagnosedBeforeTBCRO: _diagnosedBeforeTBCRO,
      everTreatedTBC: _everTreatedTBC,
      incompleteTBCtreatment: _incompleteTBCtreatment,
      malnutrition: _malnutrition,
      smokerPassiveSmoker: _smokerPassiveSmoker,
      diabetesHistory: _diabetesHistory,
      elderly: _elderly,
      weightLoss: _weightLoss,
      unexplainedFever: _unexplainedFever,
      bodyWeakness: _bodyWeakness,
      nightSweats: _nightSweats,
      shortnessOfBreath: _shortnessOfBreath,
      swollenLymphNodes: _swollenLymphNodes,
    );
  }

  void _resetForm() {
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
  }

  void _submitForm() {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedDateOfBirth == null || _selectedGender == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Lengkapi tanggal lahir dan jenis kelamin terlebih dahulu.'),
        ),
      );
      return;
    }

    _formKey.currentState!.save();

    final cubit = context.read<ScreeningCubit>();
    final weight = double.tryParse(_weightController.text) ?? 0.0;
    final height = double.tryParse(_heightController.text) ?? 0.0;
    final bmi = ScreeningCalculator.calculateBmi(weight, height);
    final isSuspected = _isSuspectedTBC();
    final contactCat = _contactCategory();

    final screeningData = ScreeningModel(
      name: _nameController.text,
      nik: _nikController.text,
      address: _addressController.text,
      occupation: _occupationController.text,
      dateOfBirth: _selectedDateOfBirth!,
      gender: _selectedGender!,
      phoneNumber: _phoneNumberController.text,
      email: _emailController.text,
      temperature: double.tryParse(_temperatureController.text) ?? 0.0,
      bloodPressure: _bloodPressureController.text,
      weight: weight,
      height: height,
      bmi: bmi,
      bmiCategoryMale: ScreeningCalculator.bmiCategoryMale(bmi),
      bmiCategoryFemale: ScreeningCalculator.bmiCategoryFemale(bmi),
      contactHistoryTBC: _contactHistoryTBC,
      contactHistoryTBCRO: _contactHistoryTBCRO,
      diagnosedBeforeTBC: _diagnosedBeforeTBC,
      diagnosedBeforeTBCRO: _diagnosedBeforeTBCRO,
      everTreatedTBC: _everTreatedTBC,
      treatedTBCMedicineName: _treatedTBCMedicineNameController.text.isNotEmpty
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
      suspectedTBC: isSuspected,
      screeningDate: DateTime.now(),
      examinerId: cubit.currentUserId,
      examinerName: name,
      examinerEmail: email,
      desa: desa,
      puskesmas: puskesmas,
      status: ScreeningCalculator.buildStatus(
        isSuspected: isSuspected,
        contactCategory: contactCat,
      ),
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

    cubit.submitScreeningForm(screeningData);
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
          _resetForm();
          setState(() => _savedDraft = null);
        } else if (state is ScreeningQueuedOffline) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                'Offline: data disimpan ke antrean lokal (${state.pendingCount} menunggu sinkronisasi).',
              ),
              backgroundColor: Colors.orange,
            ),
          );
          _resetForm();
          setState(() {
            _pendingSyncCount = state.pendingCount;
            _savedDraft = null;
          });
        } else if (state is ScreeningSyncComplete) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                state.syncedCount > 0
                    ? '${state.syncedCount} data berhasil disinkronkan!'
                    : 'Tidak ada data yang berhasil disinkronkan (masih offline).',
              ),
              backgroundColor:
                  state.syncedCount > 0 ? Colors.green : Colors.orange,
            ),
          );
          setState(() => _pendingSyncCount = state.remainingCount);
          if (state.syncedCount > 0) {
            context.read<DashboardCubit>().initData();
          }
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
          actions: [
            TextButton.icon(
              onPressed: _saveCurrentDraft,
              icon: const Icon(Icons.save_outlined, color: Colors.white),
              label: const Text(
                'Simpan Draf',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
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
              onTap: () => FocusScope.of(context).unfocus(),
              child: Form(
                key: _formKey,
                child: Column(
                  children: [
                    const ScreeningFormIntroCard(),
                    if (_savedDraft != null) ...[
                      const SizedBox(height: 12),
                      Card(
                        color: Colors.blue.shade50,
                        margin: EdgeInsets.zero,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                          side: BorderSide(color: Colors.blue.shade200),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 14, vertical: 10),
                          child: Row(
                            children: [
                              const Icon(Icons.restore_rounded,
                                  color: Color(0xFF2F6BFF)),
                              const SizedBox(width: 10),
                              const Expanded(
                                child: Text(
                                  'Ada draf skrining tersimpan.',
                                  style: TextStyle(
                                    fontWeight: FontWeight.w600,
                                    fontSize: 13,
                                  ),
                                ),
                              ),
                              TextButton(
                                onPressed: () async {
                                  await context
                                      .read<ScreeningCubit>()
                                      .clearDraft();
                                  if (!mounted) return;
                                  setState(() => _savedDraft = null);
                                },
                                child: const Text('Hapus'),
                              ),
                              ElevatedButton(
                                onPressed: () => _restoreDraft(_savedDraft!),
                                child: const Text('Pulihkan'),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                    if (_pendingSyncCount > 0) ...[
                      const SizedBox(height: 12),
                      Card(
                        color: Colors.orange.shade50,
                        margin: EdgeInsets.zero,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                          side: BorderSide(color: Colors.orange.shade200),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 14, vertical: 10),
                          child: Row(
                            children: [
                              const Icon(Icons.cloud_upload_outlined,
                                  color: Colors.deepOrange),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  '$_pendingSyncCount data menunggu sinkronisasi offline.',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w600,
                                    fontSize: 13,
                                  ),
                                ),
                              ),
                              ElevatedButton(
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.deepOrange,
                                ),
                                onPressed: () => context
                                    .read<ScreeningCubit>()
                                    .syncPendingScreenings(),
                                child: const Text('Sinkronkan'),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                    const SizedBox(height: 16),
                    _buildIdentitySection(context),
                    const SizedBox(height: 16),
                    _buildVitalsSection(),
                    const SizedBox(height: 16),
                    _buildParticipantTypeCard(),
                    const SizedBox(height: 16),
                    if (_selectedParticipantType == null ||
                        _selectedParticipantType == 'Dewasa') ...[
                      _buildAdultContactSection(),
                      const SizedBox(height: 16),
                      _buildAdultRiskFactorsSection(),
                      const SizedBox(height: 16),
                      _buildAdultSymptomsSection(),
                    ] else if (_selectedParticipantType == 'Anak') ...[
                      _buildPediatricSection(),
                    ],
                    const SizedBox(height: 18),
                    ScreeningAssessmentBanner(
                      suspected: _isSuspectedTBC(),
                      contactCategory: _contactCategory(),
                      hasSymptoms: _hasSymptoms(),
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

  Widget _buildIdentitySection(BuildContext context) {
    return ScreeningSectionCard(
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
                    validator: (value) =>
                        value!.isEmpty ? 'Tanggal Lahir harus diisi' : null,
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
                const Text(
                  'Jenis Kelamin',
                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: ScreeningSelectableOption(
                        label: 'Laki-Laki',
                        icon: Icons.male_rounded,
                        selected: _selectedGender == 'Laki-Laki',
                        onTap: () =>
                            setState(() => _selectedGender = 'Laki-Laki'),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: ScreeningSelectableOption(
                        label: 'Wanita',
                        icon: Icons.female_rounded,
                        selected: _selectedGender == 'Wanita',
                        onTap: () => setState(() => _selectedGender = 'Wanita'),
                      ),
                    ),
                  ],
                ),
                if (_selectedGender == null)
                  const Padding(
                    padding: EdgeInsets.only(left: 4.0, top: 6),
                    child: Text(
                      'Jenis kelamin harus dipilih',
                      style: TextStyle(color: Colors.red, fontSize: 12),
                    ),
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
    );
  }

  Widget _buildVitalsSection() {
    return ScreeningSectionCard(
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
                validator: (value) =>
                    value!.isEmpty ? 'Tekanan Darah harus diisi' : null,
              ),
              CustomTextField(
                controller: _weightController,
                labelText: 'Berat Badan (Kg)',
                prefixIcon: Icons.monitor_weight_outlined,
                keyboardType: TextInputType.number,
                validator: (value) =>
                    value!.isEmpty ? 'Berat Badan harus diisi' : null,
              ),
              CustomTextField(
                controller: _heightController,
                labelText: 'Tinggi Badan (Cm)',
                prefixIcon: Icons.height_outlined,
                keyboardType: TextInputType.number,
                validator: (value) =>
                    value!.isEmpty ? 'Tinggi Badan harus diisi' : null,
              ),
            ],
          ),
          ValueListenableBuilder<TextEditingValue>(
            valueListenable: _weightController,
            builder: (context, weightValue, child) {
              return ValueListenableBuilder<TextEditingValue>(
                valueListenable: _heightController,
                builder: (context, heightValue, child) {
                  final weight = double.tryParse(weightValue.text) ?? 0.0;
                  final height = double.tryParse(heightValue.text) ?? 0.0;
                  final bmi = ScreeningCalculator.calculateBmi(weight, height);
                  return Card(
                    color: Colors.teal.shade50,
                    margin: const EdgeInsets.symmetric(vertical: 10),
                    child: Padding(
                      padding: const EdgeInsets.all(12.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'IMT: ${bmi.toStringAsFixed(2)} Kg/m²',
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(height: 5),
                          Text(
                            'Untuk Laki-laki: ${ScreeningCalculator.bmiCategoryMale(bmi)}',
                          ),
                          Text(
                            'Untuk Perempuan: ${ScreeningCalculator.bmiCategoryFemale(bmi)}',
                          ),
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
    );
  }

  Widget _buildParticipantTypeCard() {
    return ScreeningSectionCard(
      icon: Icons.groups_2_outlined,
      color: Colors.indigo,
      title: 'Jenis Peserta',
      child: Row(
        children: [
          Expanded(
            child: ScreeningSelectableOption(
              label: 'Dewasa',
              icon: Icons.person_rounded,
              selected: _selectedParticipantType == 'Dewasa',
              onTap: () => setState(() => _selectedParticipantType = 'Dewasa'),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: ScreeningSelectableOption(
              label: 'Anak',
              icon: Icons.child_care_rounded,
              selected: _selectedParticipantType == 'Anak',
              onTap: () => setState(() => _selectedParticipantType = 'Anak'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAdultContactSection() {
    return ScreeningSectionCard(
      icon: Icons.group,
      color: Colors.blue,
      title: 'Pemeriksaan Kontak',
      child: ResponsiveTwoColumn(
        children: [
          ScreeningCheckboxTile(
            title: 'Riwayat Kontak TBC',
            value: _contactHistoryTBC,
            onChanged: (v) => setState(() => _contactHistoryTBC = v ?? false),
          ),
          ScreeningCheckboxTile(
            title: 'Riwayat Kontak TBC RO',
            value: _contactHistoryTBCRO,
            onChanged: (v) => setState(() => _contactHistoryTBCRO = v ?? false),
          ),
        ],
      ),
    );
  }

  Widget _buildAdultRiskFactorsSection() {
    return ScreeningSectionCard(
      icon: Icons.warning_amber_rounded,
      color: Colors.redAccent,
      title: 'Faktor Risiko',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ResponsiveTwoColumn(
            children: [
              ScreeningCheckboxTile(
                title: 'Pernah terdiagnosa TBC',
                value: _diagnosedBeforeTBC,
                onChanged: (v) =>
                    setState(() => _diagnosedBeforeTBC = v ?? false),
              ),
              ScreeningCheckboxTile(
                title: 'Pernah terdiagnosa TBC RO',
                value: _diagnosedBeforeTBCRO,
                onChanged: (v) =>
                    setState(() => _diagnosedBeforeTBCRO = v ?? false),
              ),
              ScreeningCheckboxTile(
                title: 'Pernah berobat TBC',
                value: _everTreatedTBC,
                onChanged: (v) => setState(() => _everTreatedTBC = v ?? false),
              ),
              ScreeningCheckboxTile(
                title: 'Pernah berobat TBC tapi tidak tuntas',
                value: _incompleteTBCtreatment,
                onChanged: (v) =>
                    setState(() => _incompleteTBCtreatment = v ?? false),
              ),
              ScreeningCheckboxTile(
                title: 'Malnutrisi',
                value: _malnutrition,
                onChanged: (v) => setState(() => _malnutrition = v ?? false),
              ),
              ScreeningCheckboxTile(
                title: 'Merokok/Perokok Pasif',
                value: _smokerPassiveSmoker,
                onChanged: (v) =>
                    setState(() => _smokerPassiveSmoker = v ?? false),
              ),
              ScreeningCheckboxTile(
                title: 'Riwayat DM/Kencing Manis',
                value: _diabetesHistory,
                onChanged: (v) => setState(() => _diabetesHistory = v ?? false),
              ),
              ScreeningCheckboxTile(
                title: 'Lansia > 60 tahun',
                value: _elderly,
                onChanged: (v) => setState(() => _elderly = v ?? false),
              ),
              ScreeningCheckboxTile(
                title: 'Ibu Hamil*',
                value: _pregnantWoman,
                onChanged: (v) => setState(() => _pregnantWoman = v ?? false),
              ),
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
              style: TextStyle(fontSize: 12, fontStyle: FontStyle.italic),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAdultSymptomsSection() {
    return ScreeningSectionCard(
      icon: Icons.sick,
      color: Colors.purple,
      title: 'Skrining Gejala',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Gejala Utama',
              style: TextStyle(fontWeight: FontWeight.w600)),
          ScreeningCheckboxTile(
            title: 'Batuk (semua bentuk batuk tanpa melihat durasi)',
            value: _cough,
            onChanged: (v) => setState(() => _cough = v ?? false),
          ),
          const SizedBox(height: 10),
          const Text('Gejala Tambahan',
              style: TextStyle(fontWeight: FontWeight.w600)),
          ResponsiveTwoColumn(
            children: [
              ScreeningCheckboxTile(
                title:
                    'BB turun tanpa penyebab jelas/BB tidak naik/nafsu makan turun',
                value: _weightLoss,
                onChanged: (v) => setState(() => _weightLoss = v ?? false),
              ),
              ScreeningCheckboxTile(
                title: 'Demam yang tidak diketahui penyebabnya',
                value: _unexplainedFever,
                onChanged: (v) =>
                    setState(() => _unexplainedFever = v ?? false),
              ),
              ScreeningCheckboxTile(
                title: 'Badan lemas/lesu',
                value: _bodyWeakness,
                onChanged: (v) => setState(() => _bodyWeakness = v ?? false),
              ),
              ScreeningCheckboxTile(
                title: 'Berkeringat malam hari tanpa kegiatan',
                value: _nightSweats,
                onChanged: (v) => setState(() => _nightSweats = v ?? false),
              ),
              ScreeningCheckboxTile(
                title: 'Sesak napas tanpa nyeri dada',
                value: _shortnessOfBreath,
                onChanged: (v) =>
                    setState(() => _shortnessOfBreath = v ?? false),
              ),
              ScreeningCheckboxTile(
                title: 'Ada pembesaran getah bening di leher atau diketiak',
                value: _swollenLymphNodes,
                onChanged: (v) =>
                    setState(() => _swollenLymphNodes = v ?? false),
              ),
            ],
          ),
          CustomTextField(
            controller: _otherSymptomsController,
            labelText: 'Lainnya (sebutkan)',
          ),
        ],
      ),
    );
  }

  Widget _buildPediatricSection() {
    return ScreeningSectionCard(
      icon: Icons.child_care,
      color: Colors.blue,
      title: 'Pemeriksaan Kontak TB Anak',
      child: ResponsiveTwoColumn(
        spacing: 16,
        runSpacing: 12,
        children: [
          ScreeningDropdownField<int>(
            label: 'Kontak TB',
            value: _kontakTbValue,
            items: const [
              DropdownMenuItem(value: 0, child: Text('Tidak Jelas')),
              DropdownMenuItem(
                value: 2,
                child: Text(
                  'Laporan Keluarga BTA (-) / BTA (+) tidak jelas / tidak diketahui',
                ),
              ),
              DropdownMenuItem(value: 3, child: Text('BTA (+)')),
            ],
            onChanged: (val) => setState(() => _kontakTbValue = val),
          ),
          ScreeningDropdownField<String>(
            label: 'Uji Tuberkulin',
            value: _ujiTuberkulinKey,
            items: const [
              DropdownMenuItem(value: 'negatif', child: Text('Negatif')),
              DropdownMenuItem(
                value: 'belum_diuji',
                child: Text('Belum Diuji'),
              ),
              DropdownMenuItem(
                value: 'positif',
                child: Text(
                  'Positif >= 10 mm atau >= 5 mm pada imunokompromais',
                ),
              ),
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
          ScreeningDropdownField<int>(
            label: 'Berat Badan/Keadaan Gizi',
            value: _giziValue,
            items: const [
              DropdownMenuItem(value: 0, child: Text('Normal')),
              DropdownMenuItem(
                value: 1,
                child: Text('BB/TB < 90% atau BB/U < 80%'),
              ),
              DropdownMenuItem(
                value: 2,
                child: Text(
                  'Klinis Gizi Buruk atau BB/TB < 70% atau BB/U < 60%',
                ),
              ),
            ],
            onChanged: (val) => setState(() => _giziValue = val),
          ),
          ScreeningDropdownField<int>(
            label: 'Demam yang tidak diketahui penyebabnya',
            value: _demamValue,
            items: const [
              DropdownMenuItem(value: 0, child: Text('Tidak Ada')),
              DropdownMenuItem(value: 1, child: Text('>= 2 minggu')),
            ],
            onChanged: (val) => setState(() => _demamValue = val),
          ),
          ScreeningDropdownField<int>(
            label: 'Batuk kronik',
            value: _batukKronikValue,
            items: const [
              DropdownMenuItem(value: 0, child: Text('Tidak Ada')),
              DropdownMenuItem(value: 1, child: Text('>= 3 minggu')),
            ],
            onChanged: (val) => setState(() => _batukKronikValue = val),
          ),
          ScreeningDropdownField<int>(
            label:
                'Pembesaran Kelenjar Getah limfe kolli, aksilla, atau inguinalis',
            value: _pembesaranKelenjarValue,
            items: const [
              DropdownMenuItem(value: 0, child: Text('Tidak Ada')),
              DropdownMenuItem(value: 1, child: Text('Sulit dinilai')),
              DropdownMenuItem(value: 2, child: Text('>= 3 minggu')),
            ],
            onChanged: (val) => setState(() => _pembesaranKelenjarValue = val),
          ),
          ScreeningDropdownField<String>(
            label: 'Pembengkakan tulang/sendi/panggul/lutut/falang',
            value: _pembengkakanKey,
            items: const [
              DropdownMenuItem(value: 'tidak_ada', child: Text('Tidak Ada')),
              DropdownMenuItem(
                value: 'sulit_dinilai',
                child: Text('Sulit dinilai'),
              ),
              DropdownMenuItem(value: 'ada', child: Text('Ada pembengkakan')),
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
          ScreeningDropdownField<int>(
            label: 'Foto toraks',
            value: _fotoToraksValue,
            items: const [
              DropdownMenuItem(
                value: 0,
                child: Text('Normal/kelainan tidak jelas'),
              ),
              DropdownMenuItem(value: 1, child: Text('Belum dilakukan')),
              DropdownMenuItem(
                value: 2,
                child: Text('Gambaran sugestif (mendukung) TB'),
              ),
            ],
            onChanged: (val) => setState(() => _fotoToraksValue = val),
          ),
        ],
      ),
    );
  }
}
