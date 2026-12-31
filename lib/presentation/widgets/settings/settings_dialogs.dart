import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:tbc_screening_app/data/models/desa_model.dart';
import 'package:tbc_screening_app/data/models/puskesmas_model.dart';
import 'package:tbc_screening_app/data/repositories/settings_repository.dart';
import 'package:tbc_screening_app/presentation/widgets/responsive_container.dart';
import 'package:url_launcher/url_launcher.dart';

InputDecoration _settingsInputDecoration(String label, IconData icon) {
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

/// Dialog for editing the current user's display name.
class EditProfileDialog extends StatefulWidget {
  final SettingsRepository repository;
  final String initialName;
  final String email;

  const EditProfileDialog({
    super.key,
    required this.repository,
    required this.initialName,
    required this.email,
  });

  @override
  State<EditProfileDialog> createState() => _EditProfileDialogState();
}

class _EditProfileDialogState extends State<EditProfileDialog> {
  late final TextEditingController _nameController;
  late final TextEditingController _emailController;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.initialName);
    _emailController = TextEditingController(text: widget.email);
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final newName = _nameController.text.trim();
    if (newName.isEmpty) return;
    setState(() => _saving = true);
    try {
      await widget.repository.updateCurrentUserName(newName);
      if (!mounted) return;
      Navigator.of(context).pop(true);
    } catch (e) {
      if (!mounted) return;
      setState(() => _saving = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal memperbarui profil: $e'),
          backgroundColor: Colors.redAccent,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return ResponsiveDialog(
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
              controller: _nameController,
              decoration:
                  _settingsInputDecoration('Nama Lengkap', Icons.person_outline),
            ),
            const SizedBox(height: 16),
            TextField(
              enabled: false,
              controller: _emailController,
              decoration:
                  _settingsInputDecoration('Email', Icons.email_outlined),
            ),
            const SizedBox(height: 24),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton(
                  onPressed: _saving ? null : () => Navigator.of(context).pop(false),
                  child: const Text('Batal'),
                ),
                const SizedBox(width: 12),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blueAccent,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  onPressed: _saving ? null : _save,
                  child: _saving
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                              strokeWidth: 2, color: Colors.white),
                        )
                      : const Text('Update'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Dialog displaying app version, author, and WhatsApp contact link.
class AboutAppDialog extends StatelessWidget {
  const AboutAppDialog({super.key});

  @override
  Widget build(BuildContext context) {
    return ResponsiveDialog(
      backgroundColor: Colors.white,
      borderRadius: BorderRadius.circular(24),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 28.0, vertical: 32.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: const LinearGradient(
                  colors: [Colors.orangeAccent, Colors.deepOrange],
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
                    style: TextStyle(fontWeight: FontWeight.w600, fontSize: 16),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            InkWell(
              borderRadius: BorderRadius.circular(12),
              onTap: () {
                final url = Uri.parse('https://wa.me/6285155325399');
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
                    style: TextStyle(fontWeight: FontWeight.w600, fontSize: 16),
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
                  padding: const EdgeInsets.symmetric(vertical: 14),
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
    );
  }
}

/// Dialog for updating screening targets per Puskesmas atomically.
class PuskesmasTargetsDialog extends StatefulWidget {
  final SettingsRepository repository;
  final List<PuskesmasModel> puskesmasList;

  const PuskesmasTargetsDialog({
    super.key,
    required this.repository,
    required this.puskesmasList,
  });

  @override
  State<PuskesmasTargetsDialog> createState() => _PuskesmasTargetsDialogState();
}

class _PuskesmasTargetsDialogState extends State<PuskesmasTargetsDialog> {
  final Map<String, TextEditingController> _controllers = {};
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    for (final pusk in widget.puskesmasList) {
      final id = pusk.id;
      if (id == null) continue;
      _controllers[id] = TextEditingController(
        text: pusk.screeningTarget?.toString() ?? '0',
      );
    }
  }

  @override
  void dispose() {
    for (final c in _controllers.values) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _save() async {
    setState(() => _saving = true);
    try {
      final targets = <String, int>{};
      _controllers.forEach((id, controller) {
        targets[id] = int.tryParse(controller.text.trim()) ?? 0;
      });
      await widget.repository.savePuskesmasTargets(targets);
      if (!mounted) return;
      Navigator.of(context).pop(true);
    } catch (e) {
      if (!mounted) return;
      setState(() => _saving = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal menyimpan target puskesmas: $e'),
          backgroundColor: Colors.redAccent,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return ResponsiveDialog(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.local_hospital, size: 48, color: Colors.indigo),
              const SizedBox(height: 12),
              const Text(
                'Target Screening per Puskesmas',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 24),
              ...widget.puskesmasList.where((p) => p.id != null).map(
                    (pusk) => Padding(
                      padding: const EdgeInsets.symmetric(vertical: 8.0),
                      child: TextField(
                        controller: _controllers[pusk.id!],
                        keyboardType: TextInputType.number,
                        decoration: _settingsInputDecoration(
                          pusk.name ?? 'Puskesmas Tanpa Nama',
                          Icons.local_hospital,
                        ),
                      ),
                    ),
                  ),
              const SizedBox(height: 24),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                    onPressed:
                        _saving ? null : () => Navigator.of(context).pop(false),
                    child: const Text('Batal'),
                  ),
                  const SizedBox(width: 12),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.indigo,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    onPressed: _saving ? null : _save,
                    child: _saving
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(
                                strokeWidth: 2, color: Colors.white),
                          )
                        : const Text('Simpan'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Dialog for updating screening targets per Desa atomically.
class DesaTargetsDialog extends StatefulWidget {
  final SettingsRepository repository;
  final List<DesaModel> desaList;

  const DesaTargetsDialog({
    super.key,
    required this.repository,
    required this.desaList,
  });

  @override
  State<DesaTargetsDialog> createState() => _DesaTargetsDialogState();
}

class _DesaTargetsDialogState extends State<DesaTargetsDialog> {
  final Map<String, TextEditingController> _controllers = {};
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    for (final desa in widget.desaList) {
      final id = desa.id;
      if (id == null) continue;
      _controllers[id] = TextEditingController(
        text: desa.screeningTarget?.toString() ?? '0',
      );
    }
  }

  @override
  void dispose() {
    for (final c in _controllers.values) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _save() async {
    setState(() => _saving = true);
    try {
      final targets = <String, int>{};
      _controllers.forEach((id, controller) {
        targets[id] = int.tryParse(controller.text.trim()) ?? 0;
      });
      await widget.repository.saveDesaTargets(targets);
      if (!mounted) return;
      Navigator.of(context).pop(true);
    } catch (e) {
      if (!mounted) return;
      setState(() => _saving = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal menyimpan target desa: $e'),
          backgroundColor: Colors.redAccent,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return ResponsiveDialog(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.flag, size: 48, color: Colors.teal),
              const SizedBox(height: 12),
              const Text(
                'Target Screening per Desa',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 24),
              ...widget.desaList.where((d) => d.id != null).map(
                    (desa) => Padding(
                      padding: const EdgeInsets.symmetric(vertical: 8.0),
                      child: TextField(
                        controller: _controllers[desa.id!],
                        keyboardType: TextInputType.number,
                        decoration: _settingsInputDecoration(
                          desa.name ?? 'Desa Tanpa Nama',
                          Icons.location_city,
                        ),
                      ),
                    ),
                  ),
              const SizedBox(height: 24),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                    onPressed:
                        _saving ? null : () => Navigator.of(context).pop(false),
                    child: const Text('Batal'),
                  ),
                  const SizedBox(width: 12),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.teal,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    onPressed: _saving ? null : _save,
                    child: _saving
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(
                                strokeWidth: 2, color: Colors.white),
                          )
                        : const Text('Simpan'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Dialog for creating a new TB basic information or FAQ entry.
class AddTbInfoDialog extends StatefulWidget {
  final SettingsRepository repository;

  const AddTbInfoDialog({super.key, required this.repository});

  @override
  State<AddTbInfoDialog> createState() => _AddTbInfoDialogState();
}

class _AddTbInfoDialogState extends State<AddTbInfoDialog> {
  String? _selectedType;
  String? _selectedContentType;
  final _titleController = TextEditingController();
  final _infoController = TextEditingController();
  final _questionController = TextEditingController();
  final _answerController = TextEditingController();
  final _imageUrlController = TextEditingController();
  bool _saving = false;

  @override
  void dispose() {
    _titleController.dispose();
    _infoController.dispose();
    _questionController.dispose();
    _answerController.dispose();
    _imageUrlController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_selectedType == null) return;
    if (_selectedType == 'basic') {
      if (_titleController.text.trim().isEmpty ||
          _selectedContentType == null ||
          _infoController.text.trim().isEmpty) {
        return;
      }
      setState(() => _saving = true);
      try {
        await widget.repository.addBasicTbInfo(
          title: _titleController.text,
          contentType: _selectedContentType!,
          rawContent: _infoController.text,
          imageUrl: _imageUrlController.text,
        );
        if (!mounted) return;
        Navigator.of(context).pop('Informasi dasar TB berhasil ditambahkan!');
      } catch (e) {
        if (!mounted) return;
        setState(() => _saving = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Gagal menyimpan informasi: $e')),
        );
      }
    } else if (_selectedType == 'faq') {
      if (_questionController.text.trim().isEmpty ||
          _answerController.text.trim().isEmpty) {
        return;
      }
      setState(() => _saving = true);
      try {
        await widget.repository.addFaqTbInfo(
          question: _questionController.text,
          answer: _answerController.text,
        );
        if (!mounted) return;
        Navigator.of(context).pop('FAQ TB berhasil ditambahkan!');
      } catch (e) {
        if (!mounted) return;
        setState(() => _saving = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Gagal menyimpan FAQ: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return ResponsiveDialog(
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
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 24),
              DropdownButtonFormField<String>(
                value: _selectedType,
                decoration: _settingsInputDecoration(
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
                onChanged: (value) => setState(() => _selectedType = value),
              ),
              const SizedBox(height: 16),
              if (_selectedType == 'basic') ...[
                TextField(
                  controller: _titleController,
                  decoration:
                      _settingsInputDecoration('Judul Informasi', Icons.title),
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  value: _selectedContentType,
                  decoration:
                      _settingsInputDecoration('Tipe Konten', Icons.list_alt),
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
                  onChanged: (value) =>
                      setState(() => _selectedContentType = value),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _infoController,
                  maxLines: _selectedContentType == 'list' ? 6 : 4,
                  decoration: _settingsInputDecoration(
                    _selectedContentType == 'list'
                        ? 'Isi Informasi (pisahkan dengan baris baru untuk setiap item list)'
                        : 'Isi Informasi Dasar',
                    Icons.info_outline,
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _imageUrlController,
                  decoration: _settingsInputDecoration(
                      'URL Gambar (opsional)', Icons.image),
                ),
              ],
              if (_selectedType == 'faq') ...[
                TextField(
                  controller: _questionController,
                  decoration:
                      _settingsInputDecoration('Pertanyaan', Icons.help_outline),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _answerController,
                  maxLines: 3,
                  decoration: _settingsInputDecoration(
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
                    onPressed:
                        _saving ? null : () => Navigator.of(context).pop(null),
                    child: const Text('Batal'),
                  ),
                  const SizedBox(width: 12),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.purple,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    onPressed: _saving ? null : _save,
                    child: _saving
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(
                                strokeWidth: 2, color: Colors.white),
                          )
                        : const Text('Simpan'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Shared logout confirmation dialog returning `true` when confirmed.
class LogoutConfirmationDialog extends StatelessWidget {
  const LogoutConfirmationDialog({super.key});

  static Future<bool> show(BuildContext context) async {
    final result = await showDialog<bool>(
      context: context,
      builder: (_) => const LogoutConfirmationDialog(),
    );
    return result == true;
  }

  @override
  Widget build(BuildContext context) {
    return ResponsiveDialog(
      maxWidth: 420,
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Konfirmasi Logout',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            const Text('Apakah Anda yakin ingin logout?'),
            const SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton(
                  onPressed: () => Navigator.of(context).pop(false),
                  child: const Text('Batal'),
                ),
                const SizedBox(width: 12),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.redAccent,
                    foregroundColor: Colors.white,
                  ),
                  onPressed: () => Navigator.of(context).pop(true),
                  child: const Text('Logout'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
