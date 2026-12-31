import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tbc_screening_app/core/utils/responsive.dart';
import 'package:tbc_screening_app/data/models/user_model.dart';
import 'package:tbc_screening_app/data/repositories/admin_repository.dart';
import 'package:tbc_screening_app/data/repositories/settings_repository.dart';
import 'package:tbc_screening_app/presentation/cubit/dashboard/dashboard_cubit.dart';
import 'package:tbc_screening_app/presentation/cubit/login/login_cubit.dart';
import 'package:tbc_screening_app/presentation/widgets/responsive_container.dart';
import 'package:tbc_screening_app/presentation/widgets/settings/settings_dialogs.dart';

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
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted) return;
      final value = await context.read<DashboardCubit>().fetchUserData();
      if (!mounted || value == null) return;
      setState(() => userModel = value);
    });
  }

  void _showMessage(String message, {Color backgroundColor = Colors.green}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: backgroundColor,
      ),
    );
  }

  Future<void> _openEditProfile(BuildContext context) async {
    final repo = context.read<SettingsRepository>();
    try {
      final profile = await repo.fetchCurrentUserProfile();
      if (profile == null || !context.mounted) return;
      final updated = await showDialog<bool>(
        context: context,
        builder: (_) => EditProfileDialog(
          repository: repo,
          initialName: profile.name,
          email: profile.email,
        ),
      );
      if (updated == true) {
        _showMessage('Profil berhasil diperbarui!');
      }
    } catch (e) {
      _showMessage(
        'Gagal memuat profil: $e',
        backgroundColor: Colors.redAccent,
      );
    }
  }

  Future<void> _openPuskesmasTargets(BuildContext context) async {
    final repo = context.read<SettingsRepository>();
    try {
      final puskList = await repo.fetchAllPuskesmas();
      if (!context.mounted) return;
      final saved = await showDialog<bool>(
        context: context,
        builder: (_) => PuskesmasTargetsDialog(
          repository: repo,
          puskesmasList: puskList,
        ),
      );
      if (saved == true) {
        _showMessage('Target screening puskesmas berhasil disimpan!');
      }
    } catch (e) {
      _showMessage(
        'Gagal memuat data puskesmas: $e',
        backgroundColor: Colors.redAccent,
      );
    }
  }

  Future<void> _openDesaTargets(BuildContext context) async {
    final repo = context.read<SettingsRepository>();
    try {
      final desaList = await repo.fetchAllDesa();
      if (!context.mounted) return;
      final saved = await showDialog<bool>(
        context: context,
        builder: (_) => DesaTargetsDialog(
          repository: repo,
          desaList: desaList,
        ),
      );
      if (saved == true) {
        _showMessage('Target screening desa berhasil disimpan!');
      }
    } catch (e) {
      _showMessage(
        'Gagal memuat data desa: $e',
        backgroundColor: Colors.redAccent,
      );
    }
  }

  Future<void> _openAddTbInfo(BuildContext context) async {
    final repo = context.read<SettingsRepository>();
    final message = await showDialog<String>(
      context: context,
      builder: (_) => AddTbInfoDialog(repository: repo),
    );
    if (message != null && message.isNotEmpty) {
      _showMessage(message);
    }
  }

  Future<void> _openUserManagement(BuildContext context) async {
    final adminRepo = context.read<AdminRepository>();
    try {
      final usersFuture = adminRepo.fetchAllUsers();
      final puskFuture = adminRepo.fetchAllPuskesmas();
      final desaFuture = adminRepo.fetchAllDesa();
      final users = await usersFuture;
      final puskList = await puskFuture;
      final desaList = await desaFuture;
      if (!context.mounted) return;
      await showDialog<void>(
        context: context,
        builder: (_) => UserManagementDialog(
          repository: adminRepo,
          users: users,
          puskesmasList: puskList,
          desaList: desaList,
        ),
      );
    } catch (e) {
      _showMessage(
        'Gagal memuat daftar pengguna: $e',
        backgroundColor: Colors.redAccent,
      );
    }
  }

  Future<void> _handleLogout(BuildContext context) async {
    final confirmed = await LogoutConfirmationDialog.show(context);
    if (!confirmed || !context.mounted) return;
    await context.read<LoginCubit>().signOut();
    if (!context.mounted) return;
    Navigator.of(context).pushReplacementNamed('/login');
  }

  Widget _buildSettingCard({
    required Color cardColor,
    required BorderRadius borderRadius,
    required Color avatarColor,
    required IconData avatarIcon,
    required String title,
    String? subtitle,
    Color? titleColor,
    IconData? trailingIcon,
    Color? trailingColor,
    required VoidCallback onTap,
  }) {
    return Card(
      color: cardColor,
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: borderRadius),
      child: Padding(
        padding: const EdgeInsets.all(8.0),
        child: ListTile(
          leading: CircleAvatar(
            backgroundColor: avatarColor,
            child: Icon(avatarIcon, color: Colors.white),
          ),
          title: Text(
            title,
            style: TextStyle(fontWeight: FontWeight.bold, color: titleColor),
          ),
          subtitle: subtitle != null ? Text(subtitle) : null,
          trailing: trailingIcon != null
              ? Icon(trailingIcon, color: trailingColor, size: 20)
              : null,
          onTap: onTap,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final cardColor = Theme.of(context).cardColor;
    final borderRadius = BorderRadius.circular(16);
    final isAdmin = userModel?.role == 'admin';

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
              _buildSettingCard(
                cardColor: cardColor,
                borderRadius: borderRadius,
                avatarColor: Colors.blueAccent,
                avatarIcon: Icons.person,
                title: 'Profil Pengguna',
                subtitle: 'Kelola informasi profil Anda',
                trailingIcon: Icons.edit,
                trailingColor: Colors.blueAccent,
                onTap: () => _openEditProfile(context),
              ),
              _buildSettingCard(
                cardColor: cardColor,
                borderRadius: borderRadius,
                avatarColor: Colors.orangeAccent,
                avatarIcon: Icons.info,
                title: 'Tentang Aplikasi',
                subtitle: 'Informasi versi dan lisensi',
                trailingIcon: Icons.arrow_forward_ios,
                onTap: () => showDialog<void>(
                  context: context,
                  builder: (_) => const AboutAppDialog(),
                ),
              ),
              if (isAdmin)
                _buildSettingCard(
                  cardColor: cardColor,
                  borderRadius: borderRadius,
                  avatarColor: Colors.indigo,
                  avatarIcon: Icons.local_hospital,
                  title: 'Target Screening Puskesmas',
                  subtitle:
                      'Atur jumlah target screening untuk setiap puskesmas',
                  trailingIcon: Icons.settings,
                  trailingColor: Colors.indigo,
                  onTap: () => _openPuskesmasTargets(context),
                ),
              if (isAdmin)
                _buildSettingCard(
                  cardColor: cardColor,
                  borderRadius: borderRadius,
                  avatarColor: Colors.teal,
                  avatarIcon: Icons.flag,
                  title: 'Target Screening Desa',
                  subtitle: 'Atur jumlah target screening untuk setiap desa',
                  trailingIcon: Icons.settings,
                  trailingColor: Colors.teal,
                  onTap: () => _openDesaTargets(context),
                ),
              if (isAdmin)
                _buildSettingCard(
                  cardColor: cardColor,
                  borderRadius: borderRadius,
                  avatarColor: Colors.purple,
                  avatarIcon: Icons.add,
                  title: 'Tambah Informasi TB',
                  subtitle: 'Tambah informasi dasar atau FAQ TB',
                  trailingIcon: Icons.arrow_forward_ios,
                  onTap: () => _openAddTbInfo(context),
                ),
              if (isAdmin)
                _buildSettingCard(
                  cardColor: cardColor,
                  borderRadius: borderRadius,
                  avatarColor: Colors.deepPurple,
                  avatarIcon: Icons.manage_accounts_rounded,
                  title: 'Kelola Pemeriksa & Pengguna',
                  subtitle: 'Atur peran dan wilayah Puskesmas/Desa',
                  trailingIcon: Icons.arrow_forward_ios,
                  onTap: () => _openUserManagement(context),
                ),
              _buildSettingCard(
                cardColor: cardColor,
                borderRadius: borderRadius,
                avatarColor: Colors.redAccent,
                avatarIcon: Icons.logout,
                title: 'Logout',
                titleColor: Colors.redAccent,
                onTap: () => _handleLogout(context),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
