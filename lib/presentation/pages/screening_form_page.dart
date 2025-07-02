import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:tbc_screening_app/presentation/widgets/custom_text_field_widget.dart';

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
  bool _isLoading = true;
  String? _errorMessage;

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
  int? _ujiTuberkulinValue;
  int? _giziValue;
  int? _demamValue;
  int? _batukKronikValue;
  int? _pembesaranKelenjarValue;
  int? _pembengkakanValue;
  int? _fotoToraksValue;

  @override
  void dispose() {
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
      _firebaseService.getUserCollection().snapshots().listen((snapshot) {
        if (mounted) {
          setState(() {
            name = snapshot.data()?['name'] ?? '';
            email = snapshot.data()?['email'] ?? '';
            desa = snapshot.data()?['alamat'] ?? '';
            _isLoading = false;
          });
        }
      });
    } catch (e) {
      if (mounted) {
        setState(() {
          _errorMessage = e.toString();
          _isLoading = false;
        });
      }
    }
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
        status: _isSuspectedTBC() ? 'Tersangka TBC' : 'Bukan TBC',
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
    final theme = Theme.of(context);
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
          title: const Text('Form Skrining TBC'),
          backgroundColor: Colors.blueAccent,
          foregroundColor: Colors.white,
          elevation: 0,
        ),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(18.0),
          child: InkWell(
            onTap: () {
              FocusScope.of(context).unfocus(); // Dismiss keyboard on tap
            },
            child: Form(
              key: _formKey,
              child: Column(
                children: [
                  _sectionCard(
                    icon: Icons.person,
                    color: Colors.teal,
                    title: 'Identitas Diri Peserta',
                    child: Column(
                      children: [
                        CustomTextField(
                          controller: _nameController,
                          labelText: 'Nama',
                          validator: (value) =>
                              value!.isEmpty ? 'Nama harus diisi' : null,
                        ),
                        CustomTextField(
                          controller: _nikController,
                          labelText: 'NIK',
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
                        CustomTextField(
                          controller: _addressController,
                          labelText: 'Alamat',
                          maxLines: 3,
                        ),
                        CustomTextField(
                          controller: _occupationController,
                          labelText: 'Pekerjaan',
                        ),
                        GestureDetector(
                          onTap: () => _selectDateOfBirth(context),
                          child: AbsorbPointer(
                            child: CustomTextField(
                              controller: _dobController,
                              labelText: 'Tanggal Lahir/Usia',
                              readOnly: true,
                              validator: (value) => value!.isEmpty
                                  ? 'Tanggal Lahir harus diisi'
                                  : null,
                            ),
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 8.0),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text('Jenis Kelamin:',
                                  style: TextStyle(fontSize: 16)),
                              Row(
                                children: [
                                  Expanded(
                                    child: RadioListTile<String>(
                                      title: const Text('Laki-Laki'),
                                      value: 'Laki-Laki',
                                      groupValue: _selectedGender,
                                      activeColor: Colors.teal,
                                      onChanged: (value) {
                                        setState(() {
                                          _selectedGender = value;
                                        });
                                      },
                                    ),
                                  ),
                                  Expanded(
                                    child: RadioListTile<String>(
                                      title: const Text('Wanita'),
                                      value: 'Wanita',
                                      groupValue: _selectedGender,
                                      activeColor: Colors.teal,
                                      onChanged: (value) {
                                        setState(() {
                                          _selectedGender = value;
                                        });
                                      },
                                    ),
                                  ),
                                ],
                              ),
                              if (_selectedGender == null)
                                const Padding(
                                  padding: EdgeInsets.only(left: 12.0),
                                  child: Text('Jenis kelamin harus dipilih',
                                      style: TextStyle(
                                          color: Colors.red, fontSize: 12)),
                                ),
                            ],
                          ),
                        ),
                        CustomTextField(
                          controller: _phoneNumberController,
                          labelText: 'No. HP',
                          keyboardType: TextInputType.phone,
                        ),
                        CustomTextField(
                          controller: _emailController,
                          labelText: 'Email',
                          keyboardType: TextInputType.emailAddress,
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
                        CustomTextField(
                          controller: _temperatureController,
                          labelText: 'Suhu (°C)',
                          keyboardType: TextInputType.number,
                          validator: (value) =>
                              value!.isEmpty ? 'Suhu harus diisi' : null,
                        ),
                        CustomTextField(
                          controller: _bloodPressureController,
                          labelText: 'Tekanan Darah (MmHg)',
                          validator: (value) => value!.isEmpty
                              ? 'Tekanan Darah harus diisi'
                              : null,
                        ),
                        CustomTextField(
                          controller: _weightController,
                          labelText: 'Berat Badan (Kg)',
                          keyboardType: TextInputType.number,
                          validator: (value) =>
                              value!.isEmpty ? 'Berat Badan harus diisi' : null,
                        ),
                        CustomTextField(
                          controller: _heightController,
                          labelText: 'Tinggi Badan (Cm)',
                          keyboardType: TextInputType.number,
                          validator: (value) => value!.isEmpty
                              ? 'Tinggi Badan harus diisi'
                              : null,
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
                          horizontal: 8, vertical: 18),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('Jenis Peserta:',
                              style: TextStyle(
                                  fontWeight: FontWeight.bold, fontSize: 16)),
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Expanded(
                                child: RadioListTile<String>(
                                  title: const Text('Dewasa'),
                                  value: 'Dewasa',
                                  groupValue: _selectedParticipantType,
                                  activeColor: Colors.teal,
                                  onChanged: (value) {
                                    setState(() {
                                      _selectedParticipantType = value;
                                    });
                                  },
                                ),
                              ),
                              Expanded(
                                child: RadioListTile<String>(
                                  title: const Text('Anak'),
                                  value: 'Anak',
                                  groupValue: _selectedParticipantType,
                                  activeColor: Colors.teal,
                                  onChanged: (value) {
                                    setState(() {
                                      _selectedParticipantType = value;
                                    });
                                  },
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
                      child: Column(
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
                        children: [
                          _modernCheckbox(
                              'Pernah terdiagnosa TBC', _diagnosedBeforeTBC,
                              (v) {
                            setState(() => _diagnosedBeforeTBC = v ?? false);
                          }),
                          _modernCheckbox('Pernah terdiagnosa TBC RO',
                              _diagnosedBeforeTBCRO, (v) {
                            setState(() => _diagnosedBeforeTBCRO = v ?? false);
                          }),
                          _modernCheckbox('Pernah berobat TBC', _everTreatedTBC,
                              (v) {
                            setState(() => _everTreatedTBC = v ?? false);
                          }),
                          if (_everTreatedTBC)
                            CustomTextField(
                              controller: _treatedTBCMedicineNameController,
                              labelText: 'Nama Obat',
                            ),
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
                            setState(() => _smokerPassiveSmoker = v ?? false);
                          }),
                          _modernCheckbox(
                              'Riwayat DM/Kencing Manis', _diabetesHistory,
                              (v) {
                            setState(() => _diabetesHistory = v ?? false);
                          }),
                          _modernCheckbox('Lansia > 60 tahun', _elderly, (v) {
                            setState(() => _elderly = v ?? false);
                          }),
                          _modernCheckbox('Ibu Hamil*', _pregnantWoman, (v) {
                            setState(() => _pregnantWoman = v ?? false);
                          }),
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
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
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
                          const SizedBox(height: 12),
                          _modernDropdown<int>(
                            label: 'Uji Tuberkulin',
                            value: _ujiTuberkulinValue,
                            items: const [
                              DropdownMenuItem(
                                  value: 0, child: Text('Negatif')),
                              DropdownMenuItem(
                                  value: 3, child: Text('Belum Diuji')),
                              DropdownMenuItem(
                                  value: 3,
                                  child: Text(
                                      'Positif >= 10 mm atau >= 5 mm pada imunokompromais')),
                            ],
                            onChanged: (val) =>
                                setState(() => _ujiTuberkulinValue = val),
                          ),
                          const SizedBox(height: 12),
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
                          const SizedBox(height: 12),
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
                          const SizedBox(height: 12),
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
                          const SizedBox(height: 12),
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
                          const SizedBox(height: 12),
                          _modernDropdown<int>(
                            label:
                                'Pembengkakan tulang/sendi/panggul/lutut/falang',
                            value: _pembengkakanValue,
                            items: const [
                              DropdownMenuItem(
                                  value: 0, child: Text('Tidak Ada')),
                              DropdownMenuItem(
                                  value: 1, child: Text('Sulit dinilai')),
                              DropdownMenuItem(
                                  value: 1, child: Text('Ada pembengkakan')),
                            ],
                            onChanged: (val) =>
                                setState(() => _pembengkakanValue = val),
                          ),
                          const SizedBox(height: 12),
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
                  Card(
                    color: _isSuspectedTBC()
                        ? Colors.red.shade50
                        : Colors.green.shade50,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12)),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                          vertical: 18, horizontal: 16),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Text('TERDUGA TBC: ',
                              style: TextStyle(
                                  fontSize: 16, fontWeight: FontWeight.bold)),
                          Text(
                            _isSuspectedTBC() ? 'YA' : 'TIDAK',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color:
                                  _isSuspectedTBC() ? Colors.red : Colors.green,
                            ),
                          ),
                        ],
                      ),
                    ),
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
                SizedBox(
                  width: MediaQuery.of(context).size.width / 1.5,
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
