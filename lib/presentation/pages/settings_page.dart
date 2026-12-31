import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tbc_screening_app/core/utils/responsive.dart';
import 'package:tbc_screening_app/data/models/desa_model.dart';
import 'package:tbc_screening_app/data/models/puskesmas_model.dart';
import 'package:tbc_screening_app/data/models/user_model.dart';
import 'package:tbc_screening_app/presentation/cubit/dashboard/dashboard_cubit.dart';
import 'package:tbc_screening_app/presentation/widgets/responsive_container.dart';
import 'package:url_launcher/url_launcher.dart';

class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  UserModel? userModel;

  @override
  void initState() {
    super.initState();
    Future.delayed(Duration.zero, () async {
      await context.read<DashboardCubit>().fetchUserData().then((value) {
        if (value != null) {
          setState(() {
            userModel = value;
          });
        }
      });
    });
  }

  Future<void> _showEditProfileDialog(BuildContext context) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    final doc = await FirebaseFirestore.instance
        .collection('users')
        .doc(user.uid)
        .get();
    if (!context.mounted) return;
    final nameController =
        TextEditingController(text: doc.data()?['name'] ?? '');
    final email = user.email ?? '';

    showDialog(
      context: context,
      builder: (context) => ResponsiveDialog(
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.person, size: 48, color: Colors.blueAccent),
              const SizedBox(height: 12),
              const Text(
                'Edit Profil',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 24),
              TextField(
                controller: nameController,
                decoration: _inputDecoration(
                  'Nama Lengkap',
                  Icons.person_outline,
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                enabled: false,
                decoration: _inputDecoration(
                  'Email',
                  Icons.email_outlined,
                ),
                controller: TextEditingController(text: email),
              ),
              const SizedBox(height: 24),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                    style: TextButton.styleFrom(
                      backgroundColor: Colors.redAccent,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: const Text('Batal',
                        style: TextStyle(color: Colors.white)),
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                  const SizedBox(
                    width: 12,
                  ),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.blueAccent,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: const Text('Update'),
                    onPressed: () async {
                      final newName = nameController.text.trim();
                      if (newName.isEmpty) return;
                      await FirebaseFirestore.instance
                          .collection('users')
                          .doc(user.uid)
                          .update({'name': newName});
                      if (!context.mounted) return;
                      Navigator.of(context).pop();
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Profil berhasil diperbarui!'),
                          backgroundColor: Colors.green,
                        ),
                      );
                    },
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final cardColor = Theme.of(context).cardColor;
    final borderRadius = BorderRadius.circular(16);

    return Scaffold(
      backgroundColor: const Color(0xFFF6F8FA),
      appBar: AppBar(
        title: const Text('Pengaturan'),
        backgroundColor: Colors.white,
        elevation: 0,
        foregroundColor: Colors.black87,
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(Responsive.horizontalPadding(context)),
        child: ResponsiveContainer(
          maxWidth: Responsive.settingsMaxWidth,
          child: ResponsiveTwoColumn(
            spacing: 12,
            runSpacing: 12,
            children: [
              Card(
            color: cardColor,
            elevation: 4,
            shape: RoundedRectangleBorder(borderRadius: borderRadius),
            child: Padding(
              padding: const EdgeInsets.all(8.0),
              child: ListTile(
                leading: const CircleAvatar(
                  backgroundColor: Colors.blueAccent,
                  child: Icon(Icons.person, color: Colors.white),
                ),
                title: const Text(
                  'Profil Pengguna',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                subtitle: const Text('Kelola informasi profil Anda'),
                trailing: const Icon(Icons.edit, color: Colors.blueAccent),
                onTap: () => _showEditProfileDialog(context),
              ),
            ),
          ),
          Card(
            color: cardColor,
            elevation: 4,
            shape: RoundedRectangleBorder(borderRadius: borderRadius),
            child: Padding(
              padding: const EdgeInsets.all(8.0),
              child: ListTile(
                leading: const CircleAvatar(
                  backgroundColor: Colors.orangeAccent,
                  child: Icon(Icons.info, color: Colors.white),
                ),
                title: const Text(
                  'Tentang Aplikasi',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                subtitle: const Text('Informasi versi dan lisensi'),
                trailing: const Icon(Icons.arrow_forward_ios, size: 18),
                onTap: () async {
                  showDialog(
                    context: context,
                    builder: (context) => ResponsiveDialog(
                      backgroundColor: Colors.white,
                      borderRadius: BorderRadius.circular(24),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 28.0, vertical: 32.0),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                gradient: const LinearGradient(
                                  colors: [
                                    Colors.orangeAccent,
                                    Colors.deepOrange
                                  ],
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.orangeAccent.withOpacity(0.3),
                                    blurRadius: 16,
                                    offset: const Offset(0, 8),
                                  ),
                                ],
                              ),
                              padding: const EdgeInsets.all(18),
                              child: const Icon(Icons.info_outline,
                                  size: 48, color: Colors.white),
                            ),
                            const SizedBox(height: 20),
                            const Text(
                              'Tentang Aplikasi',
                              style: TextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.bold,
                                color: Colors.orangeAccent,
                              ),
                            ),
                            const SizedBox(height: 18),
                            Container(
                              decoration: BoxDecoration(
                                color: Colors.orange.withOpacity(0.07),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              padding: const EdgeInsets.all(14),
                              child: const Row(
                                children: [
                                  Icon(Icons.person, color: Colors.orange),
                                  SizedBox(width: 10),
                                  Text(
                                    'Dwiqy Fahlavi',
                                    style: TextStyle(
                                      fontWeight: FontWeight.w600,
                                      fontSize: 16,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 14),
                            InkWell(
                              borderRadius: BorderRadius.circular(12),
                              onTap: () {
                                final url =
                                    Uri.parse('https://wa.me/6285155325399');
                                launchUrl(
                                  url,
                                  mode: kIsWeb
                                      ? LaunchMode.platformDefault
                                      : LaunchMode.externalApplication,
                                  webOnlyWindowName: '_blank',
                                );
                              },
                              child: Container(
                                decoration: BoxDecoration(
                                  color: Colors.green.withOpacity(0.07),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                padding: const EdgeInsets.all(14),
                                child: const Row(
                                  children: [
                                    Icon(Icons.phone, color: Colors.green),
                                    SizedBox(width: 10),
                                    Text(
                                      '085155325399',
                                      style: TextStyle(
                                        color: Colors.blue,
                                        fontWeight: FontWeight.w600,
                                        decoration: TextDecoration.underline,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            const SizedBox(height: 14),
                            Container(
                              decoration: BoxDecoration(
                                color: Colors.blue.withOpacity(0.07),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              padding: const EdgeInsets.all(14),
                              child: const Row(
                                children: [
                                  Icon(Icons.verified, color: Colors.blue),
                                  SizedBox(width: 10),
                                  Text(
                                    'Versi: 1.2.2',
                                    style: TextStyle(
                                      fontWeight: FontWeight.w600,
                                      fontSize: 16,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 28),
                            SizedBox(
                              width: double.infinity,
                              child: ElevatedButton(
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.orangeAccent,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  elevation: 0,
                                  padding:
                                      const EdgeInsets.symmetric(vertical: 14),
                                ),
                                onPressed: () => Navigator.of(context).pop(),
                                child: const Text(
                                  'Tutup',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 16,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
          if (userModel?.role == 'admin')
            Card(
              color: cardColor,
              elevation: 4,
              shape: RoundedRectangleBorder(borderRadius: borderRadius),
              child: Padding(
                padding: const EdgeInsets.all(8.0),
                child: ListTile(
                  leading: const CircleAvatar(
                    backgroundColor: Colors.indigo,
                    child: Icon(Icons.local_hospital, color: Colors.white),
                  ),
                  title: const Text(
                    'Target Screening Puskesmas',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  subtitle: const Text(
                      'Atur jumlah target screening untuk setiap puskesmas'),
                  trailing: const Icon(Icons.settings, color: Colors.indigo),
                  onTap: () async {
                    final puskDoc = await FirebaseFirestore.instance
                        .collection('puskesmas')
                        .get();
                    final puskList = puskDoc.docs
                        .map((doc) =>
                            PuskesmasModel.fromJson(doc.data(), doc.id))
                        .toList();
                    final controllers = <String, TextEditingController>{};
                    for (final pusk in puskList) {
                      final key = pusk.name ?? pusk.id!;
                      controllers[key] = TextEditingController(
                        text: pusk.screeningTarget?.toString() ?? '0',
                      );
                    }
                    if (!context.mounted) return;
                    showDialog(
                      context: context,
                      builder: (context) => ResponsiveDialog(
                        borderRadius: BorderRadius.circular(16),
                        child: Padding(
                          padding: const EdgeInsets.all(24.0),
                          child: SingleChildScrollView(
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(Icons.local_hospital,
                                    size: 48, color: Colors.indigo),
                                const SizedBox(height: 12),
                                const Text(
                                  'Target Screening per Puskesmas',
                                  style: TextStyle(
                                      fontSize: 20,
                                      fontWeight: FontWeight.bold),
                                ),
                                const SizedBox(height: 24),
                                ...puskList.map<Widget>((pusk) {
                                  final key = pusk.name ?? pusk.id!;
                                  return Padding(
                                    padding: const EdgeInsets.symmetric(
                                        vertical: 8.0),
                                    child: TextField(
                                      controller: controllers[key],
                                      keyboardType: TextInputType.number,
                                      decoration: _inputDecoration(
                                        pusk.name ?? 'Puskesmas Tanpa Nama',
                                        Icons.local_hospital,
                                      ),
                                    ),
                                  );
                                }),
                                const SizedBox(height: 24),
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.end,
                                  children: [
                                    TextButton(
                                      style: TextButton.styleFrom(
                                        backgroundColor: Colors.redAccent,
                                        shape: RoundedRectangleBorder(
                                          borderRadius:
                                              BorderRadius.circular(12),
                                        ),
                                      ),
                                      child: const Text('Batal',
                                          style:
                                              TextStyle(color: Colors.white)),
                                      onPressed: () =>
                                          Navigator.of(context).pop(),
                                    ),
                                    const SizedBox(width: 12),
                                    ElevatedButton(
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: Colors.indigo,
                                        shape: RoundedRectangleBorder(
                                          borderRadius:
                                              BorderRadius.circular(12),
                                        ),
                                      ),
                                      child: const Text('Simpan'),
                                      onPressed: () async {
                                        for (final pusk in puskList) {
                                          final key = pusk.name ?? pusk.id!;
                                          final value = int.tryParse(
                                                  controllers[key]?.text ??
                                                      '0') ??
                                              0;
                                          if (pusk.id != null) {
                                            await FirebaseFirestore.instance
                                                .collection('puskesmas')
                                                .doc(pusk.id)
                                                .set({
                                              'screening_target': value,
                                              'screeningTarget': value,
                                            }, SetOptions(merge: true));
                                          }
                                        }
                                        if (!context.mounted) return;
                                        Navigator.of(context).pop();
                                        ScaffoldMessenger.of(context)
                                            .showSnackBar(
                                          const SnackBar(
                                            content: Text(
                                                'Target screening puskesmas berhasil disimpan!'),
                                            backgroundColor: Colors.green,
                                          ),
                                        );
                                      },
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
          if (userModel?.role == 'admin')
            Card(
              color: cardColor,
              elevation: 4,
              shape: RoundedRectangleBorder(borderRadius: borderRadius),
              child: Padding(
                padding: const EdgeInsets.all(8.0),
                child: ListTile(
                  leading: const CircleAvatar(
                    backgroundColor: Colors.teal,
                    child: Icon(Icons.flag, color: Colors.white),
                  ),
                  title: const Text(
                    'Target Screening Desa',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  subtitle: const Text(
                      'Atur jumlah target screening untuk setiap desa'),
                  trailing: const Icon(Icons.settings, color: Colors.teal),
                  onTap: () async {
                    final desaDoc = await FirebaseFirestore.instance
                        .collection('desa')
                        .get();
                    final desaList = desaDoc.docs
                        .map((doc) => DesaModel.fromJson({
                              'id': doc.id,
                              ...doc.data(),
                            }))
                        .toList();
                    final controllers = <String, TextEditingController>{};
                    for (final desa in desaList) {
                      final key = desa.id ?? desa.name!;
                      controllers[key] = TextEditingController(
                        text: desa.screeningTarget?.toString() ?? '0',
                      );
                    }
                    if (!context.mounted) return;
                    showDialog(
                      context: context,
                      builder: (context) => ResponsiveDialog(
                        borderRadius: BorderRadius.circular(16),
                        child: Padding(
                          padding: const EdgeInsets.all(24.0),
                          child: SingleChildScrollView(
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(Icons.flag,
                                    size: 48, color: Colors.teal),
                                const SizedBox(height: 12),
                                const Text(
                                  'Target Screening per Desa',
                                  style: TextStyle(
                                      fontSize: 20,
                                      fontWeight: FontWeight.bold),
                                ),
                                const SizedBox(height: 24),
                                ...desaList.map<Widget>((desa) {
                                  final key = desa.id ?? desa.name!;
                                  return Padding(
                                    padding: const EdgeInsets.symmetric(
                                        vertical: 8.0),
                                    child: TextField(
                                      controller: controllers[key],
                                      keyboardType: TextInputType.number,
                                      decoration: _inputDecoration(
                                        desa.name ?? 'Desa Tanpa Nama',
                                        Icons.location_city,
                                      ),
                                    ),
                                  );
                                }),
                                const SizedBox(height: 24),
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.end,
                                  children: [
                                    TextButton(
                                      style: TextButton.styleFrom(
                                        backgroundColor: Colors.redAccent,
                                        shape: RoundedRectangleBorder(
                                          borderRadius:
                                              BorderRadius.circular(12),
                                        ),
                                      ),
                                      child: const Text('Batal',
                                          style:
                                              TextStyle(color: Colors.white)),
                                      onPressed: () =>
                                          Navigator.of(context).pop(),
                                    ),
                                    const SizedBox(width: 12),
                                    ElevatedButton(
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: Colors.teal,
                                        shape: RoundedRectangleBorder(
                                          borderRadius:
                                              BorderRadius.circular(12),
                                        ),
                                      ),
                                      child: const Text('Simpan'),
                                      onPressed: () async {
                                        for (final desa in desaList) {
                                          final key = desa.id ?? desa.name!;
                                          final value = int.tryParse(
                                                  controllers[key]?.text ??
                                                      '0') ??
                                              0;
                                          if (desa.id != null) {
                                            await FirebaseFirestore.instance
                                                .collection('desa')
                                                .doc(desa.id)
                                                .set({
                                              'screening_target': value,
                                            }, SetOptions(merge: true));
                                          }
                                        }
                                        if (!context.mounted) return;
                                        Navigator.of(context).pop();
                                        ScaffoldMessenger.of(context)
                                            .showSnackBar(
                                          const SnackBar(
                                            content: Text(
                                                'Target screening desa berhasil disimpan!'),
                                            backgroundColor: Colors.green,
                                          ),
                                        );
                                      },
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
          if (userModel?.role == 'admin')
            Card(
              color: cardColor,
              elevation: 4,
              shape: RoundedRectangleBorder(borderRadius: borderRadius),
              child: Padding(
                padding: const EdgeInsets.all(8.0),
                child: ListTile(
                  leading: const CircleAvatar(
                    backgroundColor: Colors.purple,
                    child: Icon(Icons.add, color: Colors.white),
                  ),
                  title: const Text(
                    'Tambah Informasi TB',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  subtitle: const Text('Tambah informasi dasar atau FAQ TB'),
                  trailing: const Icon(Icons.arrow_forward_ios, size: 18),
                  onTap: () async {
                    String? selectedType;
                    String? selectedContentType;
                    final titleController = TextEditingController();
                    final infoController = TextEditingController();
                    final questionController = TextEditingController();
                    final answerController = TextEditingController();
                    final imageUrlController = TextEditingController();

                    await showDialog(
                      context: context,
                      builder: (context) => StatefulBuilder(
                        builder: (context, setState) => ResponsiveDialog(
                          borderRadius: BorderRadius.circular(16),
                          child: Padding(
                            padding: const EdgeInsets.all(24.0),
                            child: SingleChildScrollView(
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Icon(Icons.add_circle_outline,
                                      size: 48, color: Colors.purple),
                                  const SizedBox(height: 12),
                                  const Text(
                                    'Tambah Informasi TB',
                                    style: TextStyle(
                                        fontSize: 20,
                                        fontWeight: FontWeight.bold),
                                  ),
                                  const SizedBox(height: 24),
                                  DropdownButtonFormField<String>(
                                    value: selectedType,
                                    decoration: _inputDecoration(
                                        'Pilih Tipe Informasi', Icons.category),
                                    items: const [
                                      DropdownMenuItem(
                                        value: 'basic',
                                        child: Text('Informasi Dasar'),
                                      ),
                                      DropdownMenuItem(
                                        value: 'faq',
                                        child: Text('FAQ'),
                                      ),
                                    ],
                                    onChanged: (value) {
                                      setState(() {
                                        selectedType = value;
                                      });
                                    },
                                  ),
                                  const SizedBox(height: 16),
                                  if (selectedType == 'basic') ...[
                                    TextField(
                                      controller: titleController,
                                      decoration: _inputDecoration(
                                        'Judul Informasi',
                                        Icons.title,
                                      ),
                                    ),
                                    const SizedBox(height: 12),
                                    DropdownButtonFormField<String>(
                                      value: selectedContentType,
                                      decoration: _inputDecoration(
                                          'Tipe Konten', Icons.list_alt),
                                      items: const [
                                        DropdownMenuItem(
                                          value: 'paragraph',
                                          child: Text('Paragraf'),
                                        ),
                                        DropdownMenuItem(
                                          value: 'list',
                                          child: Text('List'),
                                        ),
                                      ],
                                      onChanged: (value) {
                                        setState(() {
                                          selectedContentType = value;
                                        });
                                      },
                                    ),
                                    const SizedBox(height: 12),
                                    TextField(
                                      controller: infoController,
                                      maxLines:
                                          selectedContentType == 'list' ? 6 : 4,
                                      decoration: _inputDecoration(
                                        selectedContentType == 'list'
                                            ? 'Isi Informasi (pisahkan dengan baris baru untuk setiap item list)'
                                            : 'Isi Informasi Dasar',
                                        Icons.info_outline,
                                      ),
                                    ),
                                    const SizedBox(height: 12),
                                    TextField(
                                      controller: imageUrlController,
                                      decoration: _inputDecoration(
                                        'URL Gambar (opsional)',
                                        Icons.image,
                                      ),
                                    ),
                                  ],
                                  if (selectedType == 'faq') ...[
                                    TextField(
                                      controller: questionController,
                                      decoration: _inputDecoration(
                                        'Pertanyaan',
                                        Icons.help_outline,
                                      ),
                                    ),
                                    const SizedBox(height: 12),
                                    TextField(
                                      controller: answerController,
                                      maxLines: 3,
                                      decoration: _inputDecoration(
                                        'Jawaban',
                                        Icons.question_answer_outlined,
                                      ),
                                    ),
                                  ],
                                  const SizedBox(height: 24),
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.end,
                                    children: [
                                      TextButton(
                                        style: TextButton.styleFrom(
                                          backgroundColor: Colors.redAccent,
                                          shape: RoundedRectangleBorder(
                                            borderRadius:
                                                BorderRadius.circular(12),
                                          ),
                                        ),
                                        child: const Text('Batal',
                                            style:
                                                TextStyle(color: Colors.white)),
                                        onPressed: () =>
                                            Navigator.of(context).pop(),
                                      ),
                                      const SizedBox(width: 12),
                                      ElevatedButton(
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor: Colors.purple,
                                          shape: RoundedRectangleBorder(
                                            borderRadius:
                                                BorderRadius.circular(12),
                                          ),
                                        ),
                                        child: const Text('Simpan'),
                                        onPressed: () async {
                                          if (selectedType == null) return;
                                          if (selectedType == 'basic' &&
                                              titleController.text
                                                  .trim()
                                                  .isNotEmpty &&
                                              selectedContentType != null &&
                                              infoController.text
                                                  .trim()
                                                  .isNotEmpty) {
                                            await FirebaseFirestore.instance
                                                .collection('tb_info')
                                                .add({
                                              'category': 'basic',
                                              'title':
                                                  titleController.text.trim(),
                                              'content': selectedContentType ==
                                                      'list'
                                                  ? infoController.text
                                                      .trim()
                                                      .split('\n')
                                                      .where((e) =>
                                                          e.trim().isNotEmpty)
                                                      .toList()
                                                  : infoController.text.trim(),
                                              'type': selectedContentType,
                                              'imageUrl': imageUrlController
                                                  .text
                                                  .trim(),
                                            });
                                            if (!context.mounted) return;
                                            Navigator.of(context).pop();
                                            ScaffoldMessenger.of(context)
                                                .showSnackBar(
                                              const SnackBar(
                                                content: Text(
                                                    'Informasi dasar TB berhasil ditambahkan!'),
                                                backgroundColor: Colors.green,
                                              ),
                                            );
                                          } else if (selectedType == 'faq' &&
                                              questionController.text
                                                  .trim()
                                                  .isNotEmpty &&
                                              answerController.text
                                                  .trim()
                                                  .isNotEmpty) {
                                            await FirebaseFirestore.instance
                                                .collection('tb_info')
                                                .add({
                                              'category': 'faq',
                                              'title': questionController.text
                                                  .trim(),
                                              'content':
                                                  answerController.text.trim(),
                                              'type': 'paragraph',
                                            });
                                            if (!context.mounted) return;
                                            Navigator.of(context).pop();
                                            ScaffoldMessenger.of(context)
                                                .showSnackBar(
                                              const SnackBar(
                                                content: Text(
                                                    'FAQ TB berhasil ditambahkan!'),
                                                backgroundColor: Colors.green,
                                              ),
                                            );
                                          }
                                        },
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
          Card(
            color: cardColor,
            elevation: 4,
            shape: RoundedRectangleBorder(borderRadius: borderRadius),
            child: Padding(
              padding: const EdgeInsets.all(8.0),
              child: ListTile(
                leading: const CircleAvatar(
                  backgroundColor: Colors.redAccent,
                  child: Icon(Icons.logout, color: Colors.white),
                ),
                title: const Text(
                  'Logout',
                  style: TextStyle(
                    color: Colors.redAccent,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                onTap: () {
                  showDialog(
                    context: context,
                    builder: (context) => ResponsiveDialog(
                      maxWidth: 420,
                      borderRadius: BorderRadius.circular(16),
                      child: Padding(
                        padding: const EdgeInsets.all(24),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Konfirmasi Logout',
                              style: TextStyle(
                                  fontSize: 18, fontWeight: FontWeight.bold),
                            ),
                            const SizedBox(height: 12),
                            const Text('Apakah Anda yakin ingin logout?'),
                            const SizedBox(height: 20),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.end,
                              children: [
                                TextButton(
                                  onPressed: () => Navigator.of(context).pop(),
                                  child: const Text(
                                    'Batal',
                                    style: TextStyle(color: Colors.white),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                TextButton(
                                  style: ButtonStyle(
                                    backgroundColor:
                                        WidgetStateProperty.all<Color>(
                                            Colors.redAccent),
                                  ),
                                  onPressed: () {
                                    Navigator.of(context).pop();
                                    FirebaseAuth.instance.signOut();
                                    Navigator.of(context)
                                        .pushReplacementNamed('/login');
                                  },
                                  child: const Text(
                                    'Logout',
                                    style: TextStyle(color: Colors.white),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
            ],
          ),
        ),
      ),
    );
  }

  InputDecoration _inputDecoration(String label, IconData icon) {
    return InputDecoration(
      prefixIcon: Icon(icon, color: Colors.blueAccent),
      labelText: label,
      filled: true,
      fillColor: Colors.blueGrey[50],
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide.none,
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: Colors.blueAccent, width: 2),
      ),
      labelStyle: const TextStyle(color: Colors.blueGrey),
    );
  }
}
