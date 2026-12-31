import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:tbc_screening_app/core/utils/responsive.dart';
import 'package:tbc_screening_app/data/models/screening_model.dart';
import 'package:tbc_screening_app/data/models/user_model.dart';
import 'package:tbc_screening_app/presentation/cubit/dashboard/dashboard_cubit.dart';
import 'package:tbc_screening_app/presentation/cubit/screening_cubit.dart';
import 'package:tbc_screening_app/presentation/widgets/responsive_container.dart';

class DetailScreeningPersonPage extends StatefulWidget {
  final ScreeningModel screening;

  const DetailScreeningPersonPage({super.key, required this.screening});

  @override
  State<DetailScreeningPersonPage> createState() =>
      _DetailScreeningPersonPageState();
}

class _DetailScreeningPersonPageState extends State<DetailScreeningPersonPage> {
  String status = '';
  UserModel? userModel;
  String _formatDate(DateTime date) =>
      DateFormat('dd MMM yyyy', 'id_ID').format(date);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted) return;
      final value = await context.read<DashboardCubit>().fetchUserData();
      if (!mounted || value == null) return;
      setState(() {
        userModel = value;
        status = widget.screening.status;
      });
    });
  }

  Widget _buildInfoTile(
    BuildContext context, {
    required IconData icon,
    required String label,
    required String value,
    Color? valueColor,
    Function()? onTap,
    bool selectable = false,
    bool copyable = false,
  }) {
    final theme = Theme.of(context);
    final valueStyle = theme.textTheme.bodyLarge?.copyWith(
      color: valueColor ?? theme.textTheme.bodyLarge?.color,
      fontWeight: FontWeight.w600,
    );
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            decoration: BoxDecoration(
              color: theme.colorScheme.primary.withOpacity(0.08),
              borderRadius: BorderRadius.circular(10),
            ),
            padding: const EdgeInsets.all(8),
            child: Icon(icon, color: theme.colorScheme.primary, size: 22),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: Colors.grey[600],
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 2),
                selectable
                    ? SelectableText(value, style: valueStyle)
                    : Text(value, style: valueStyle),
              ],
            ),
          ),
          if (copyable && value.isNotEmpty)
            IconButton(
              icon: const Icon(Icons.copy_rounded,
                  color: Colors.blueGrey, size: 18),
              tooltip: 'Salin $label',
              onPressed: () async {
                await Clipboard.setData(ClipboardData(text: value));
                if (!context.mounted) return;
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('$label disalin'),
                    duration: const Duration(seconds: 2),
                  ),
                );
              },
            ),
          if (onTap != null)
            IconButton(
              icon: const Icon(Icons.edit, color: Colors.blueAccent),
              onPressed: onTap,
            ),
        ],
      ),
    );
  }

  Widget _buildBoolTile(BuildContext context,
      {required String label, required bool value}) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Icon(
            value ? Icons.check_circle : Icons.cancel,
            color: value ? Colors.green : Colors.redAccent,
            size: 22,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              label,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: Colors.grey[800],
                fontWeight: FontWeight.w500,
              ),
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isMale = widget.screening.gender.toLowerCase() == 'male';
    final bmiCategory = isMale
        ? widget.screening.bmiCategoryMale
        : widget.screening.bmiCategoryFemale;

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: const Text('Detail Skrining'),
        backgroundColor: Colors.transparent,
        elevation: 0,
        foregroundColor: Colors.white,
        actions: [
          if (userModel?.role == 'admin')
            IconButton(
              icon: const Icon(Icons.delete, color: Colors.red),
              tooltip: 'Hapus Data',
              onPressed: () async {
                final confirm = await showDialog<bool>(
                  context: context,
                  builder: (context) => ResponsiveDialog(
                    maxWidth: 440,
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Konfirmasi Hapus',
                            style: TextStyle(
                                fontSize: 18, fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(height: 12),
                          const Text(
                              'Apakah Anda yakin ingin menghapus data skrining ini?'),
                          const SizedBox(height: 20),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.end,
                            children: [
                              TextButton(
                                onPressed: () => Navigator.pop(context, false),
                                child: const Text('Batal'),
                              ),
                              const SizedBox(width: 12),
                              ElevatedButton(
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.red,
                                ),
                                onPressed: () => Navigator.pop(context, true),
                                child: const Text('Hapus',
                                    style: TextStyle(color: Colors.white)),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                );
                if (confirm == true && widget.screening.id != null) {
                  if (!context.mounted) return;
                  final result = await context
                      .read<ScreeningCubit>()
                      .deleteScreening(widget.screening.id!);
                  if (!mounted) return;
                  result.fold(
                    (failure) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            'Gagal menghapus: ${failure.properties.first}',
                          ),
                          backgroundColor: Colors.redAccent,
                        ),
                      );
                    },
                    (_) {
                      Navigator.pop(context);
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Data skrining berhasil dihapus'),
                        ),
                      );
                    },
                  );
                }
              },
            ),
        ],
      ),
      body: Stack(
        children: [
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  Color(0xFF87CEEB), // Sky blue
                  Color(0xFFE0F7FA), // Light sky blue
                  Colors.white,
                ],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
              ),
            ),
          ),
          Align(
            alignment: Alignment.topCenter,
            child: Padding(
              padding: const EdgeInsets.only(top: 110),
              child: CircleAvatar(
                radius: 54,
                backgroundColor: Colors.white,
                child: CircleAvatar(
                  radius: 50,
                  backgroundColor: Colors.blue[100],
                  child: Icon(
                    isMale ? Icons.male : Icons.female,
                    size: 60,
                    color: Colors.blueAccent,
                  ),
                ),
              ),
            ),
          ),
          Align(
            alignment: Alignment.topCenter,
            child: Padding(
              padding: const EdgeInsets.only(top: 196),
              child: SingleChildScrollView(
                padding: EdgeInsets.symmetric(
                  horizontal: Responsive.horizontalPadding(context),
                  vertical: 24,
                ),
                child: ResponsiveContainer(
                  maxWidth: Responsive.formMaxWidth,
                  child: Card(
                    elevation: 16,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(32),
                    ),
                    child: Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: context.isMobile ? 20 : 32,
                        vertical: 32,
                      ),
                      child: Builder(
                        builder: (context) {
                          final personalAndVitals = Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Data Peserta & Tanda Vital',
                                style: theme.textTheme.titleMedium?.copyWith(
                                  color: theme.colorScheme.primary,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 8),
                              _buildInfoTile(
                                context,
                                icon: Icons.badge,
                                label: 'NIK',
                                value: widget.screening.nik,
                                selectable: true,
                                copyable: true,
                              ),
                              _buildInfoTile(
                                context,
                                icon: Icons.home,
                                label: 'Alamat',
                                value: widget.screening.address,
                                selectable: true,
                              ),
                              _buildInfoTile(
                                context,
                                icon: Icons.work,
                                label: 'Pekerjaan',
                                value: widget.screening.occupation,
                              ),
                              _buildInfoTile(
                                context,
                                icon: Icons.phone,
                                label: 'No. Telepon',
                                value: widget.screening.phoneNumber,
                                selectable: true,
                                copyable: true,
                              ),
                              _buildInfoTile(
                                context,
                                icon: Icons.email,
                                label: 'Email',
                                value: widget.screening.email,
                                selectable: true,
                                copyable: true,
                              ),
                              _buildInfoTile(
                                context,
                                icon: Icons.thermostat,
                                label: 'Suhu Tubuh',
                                value: '${widget.screening.temperature} °C',
                              ),
                              _buildInfoTile(
                                context,
                                icon: Icons.monitor_heart,
                                label: 'Tekanan Darah',
                                value: widget.screening.bloodPressure,
                              ),
                              _buildInfoTile(
                                context,
                                icon: Icons.monitor_weight,
                                label: 'Berat Badan',
                                value: '${widget.screening.weight} kg',
                              ),
                              _buildInfoTile(
                                context,
                                icon: Icons.height,
                                label: 'Tinggi Badan',
                                value: '${widget.screening.height} cm',
                              ),
                              _buildInfoTile(
                                context,
                                icon: Icons.calculate,
                                label: 'IMT',
                                value:
                                    '${widget.screening.bmi.toStringAsFixed(2)} ($bmiCategory)',
                              ),
                              const SizedBox(height: 12),
                              Divider(
                                height: 1,
                                thickness: 1.2,
                                color:
                                    theme.colorScheme.primary.withOpacity(0.15),
                              ),
                              const SizedBox(height: 12),
                              _buildInfoTile(
                                context,
                                icon: Icons.calendar_today,
                                label: 'Tanggal Skrining',
                                value:
                                    _formatDate(widget.screening.screeningDate),
                              ),
                              _buildInfoTile(
                                context,
                                icon: Icons.person_search,
                                label: 'Pemeriksa',
                                value:
                                    '${widget.screening.examinerName} (${widget.screening.examinerEmail})',
                              ),
                            ],
                          );

                          final medicalAndSymptoms = Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Riwayat Medis & Risiko',
                                style: theme.textTheme.titleMedium?.copyWith(
                                  color: theme.colorScheme.primary,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 8),
                              _buildBoolTile(context,
                                  label: 'Riwayat Kontak TBC',
                                  value: widget.screening.contactHistoryTBC),
                              _buildBoolTile(context,
                                  label: 'Riwayat Kontak TBC RO',
                                  value: widget.screening.contactHistoryTBCRO),
                              _buildBoolTile(context,
                                  label: 'Pernah Didiagnosis TBC',
                                  value: widget.screening.diagnosedBeforeTBC),
                              _buildBoolTile(context,
                                  label: 'Pernah Didiagnosis TBC RO',
                                  value: widget.screening.diagnosedBeforeTBCRO),
                              _buildBoolTile(context,
                                  label: 'Pernah Diobati TBC',
                                  value: widget.screening.everTreatedTBC),
                              if (widget.screening.treatedTBCMedicineName !=
                                      null &&
                                  widget.screening.treatedTBCMedicineName!
                                      .isNotEmpty)
                                _buildInfoTile(
                                  context,
                                  icon: Icons.medication,
                                  label: 'Obat TBC yang Pernah Dikonsumsi',
                                  value:
                                      widget.screening.treatedTBCMedicineName!,
                                ),
                              _buildBoolTile(context,
                                  label: 'Pengobatan TBC Tidak Tuntas',
                                  value:
                                      widget.screening.incompleteTBCtreatment),
                              _buildBoolTile(context,
                                  label: 'Malnutrisi',
                                  value: widget.screening.malnutrition),
                              _buildBoolTile(context,
                                  label: 'Perokok/Perokok Pasif',
                                  value: widget.screening.smokerPassiveSmoker),
                              _buildBoolTile(context,
                                  label: 'Riwayat Diabetes',
                                  value: widget.screening.diabetesHistory),
                              _buildBoolTile(context,
                                  label: 'Lansia',
                                  value: widget.screening.elderly),
                              _buildBoolTile(context,
                                  label: 'Ibu Hamil',
                                  value: widget.screening.pregnantWoman),
                              const SizedBox(height: 12),
                              Divider(
                                height: 1,
                                thickness: 1.2,
                                color:
                                    theme.colorScheme.primary.withOpacity(0.15),
                              ),
                              const SizedBox(height: 12),
                              Text(
                                'Gejala',
                                style: theme.textTheme.titleMedium?.copyWith(
                                  color: theme.colorScheme.primary,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 8),
                              _buildBoolTile(context,
                                  label: 'Batuk',
                                  value: widget.screening.cough),
                              _buildBoolTile(context,
                                  label: 'Penurunan Berat Badan',
                                  value: widget.screening.weightLoss),
                              _buildBoolTile(context,
                                  label: 'Demam Tanpa Sebab',
                                  value: widget.screening.unexplainedFever),
                              _buildBoolTile(context,
                                  label: 'Lemas',
                                  value: widget.screening.bodyWeakness),
                              _buildBoolTile(context,
                                  label: 'Berkeringat di Malam Hari',
                                  value: widget.screening.nightSweats),
                              _buildBoolTile(context,
                                  label: 'Sesak Napas',
                                  value: widget.screening.shortnessOfBreath),
                              _buildBoolTile(context,
                                  label: 'Pembengkakan Kelenjar Getah Bening',
                                  value: widget.screening.swollenLymphNodes),
                              if (widget.screening.otherSymptoms != null &&
                                  widget.screening.otherSymptoms!.isNotEmpty)
                                _buildInfoTile(
                                  context,
                                  icon: Icons.info_outline,
                                  label: 'Gejala Lainnya',
                                  value: widget.screening.otherSymptoms!,
                                ),
                              const SizedBox(height: 12),
                              Divider(
                                height: 1,
                                thickness: 1.2,
                                color:
                                    theme.colorScheme.primary.withOpacity(0.15),
                              ),
                              const SizedBox(height: 12),
                              _buildBoolTile(context,
                                  label: 'Tersangka TBC',
                                  value: widget.screening.suspectedTBC),
                            ],
                          );

                          return Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                widget.screening.name,
                                style: theme.textTheme.headlineSmall?.copyWith(
                                  fontWeight: FontWeight.bold,
                                  color: theme.colorScheme.primary,
                                ),
                                textAlign: TextAlign.center,
                              ),
                              const SizedBox(height: 6),
                              Text(
                                '${_formatDate(widget.screening.dateOfBirth)} • ${isMale ? "Laki-laki" : "Perempuan"}',
                                style: theme.textTheme.bodyMedium?.copyWith(
                                  color: Colors.grey[700],
                                ),
                              ),
                              const SizedBox(height: 6),
                              _buildInfoTile(
                                context,
                                icon: Icons.check_circle,
                                label: 'Status',
                                value: status.isNotEmpty
                                    ? status
                                    : widget.screening.status,
                                onTap: userModel?.role == 'admin'
                                    ? () {
                                        showDialog(
                                          context: context,
                                          builder: (dialogContext) {
                                            String newStatus =
                                                widget.screening.status;
                                            return ResponsiveDialog(
                                              maxWidth: 440,
                                              child: Padding(
                                                padding:
                                                    const EdgeInsets.all(24),
                                                child: Column(
                                                  mainAxisSize:
                                                      MainAxisSize.min,
                                                  crossAxisAlignment:
                                                      CrossAxisAlignment.start,
                                                  children: [
                                                    const Text(
                                                      'Edit Status',
                                                      style: TextStyle(
                                                        fontSize: 18,
                                                        fontWeight:
                                                            FontWeight.bold,
                                                      ),
                                                    ),
                                                    const SizedBox(height: 16),
                                                    TextFormField(
                                                      initialValue: newStatus,
                                                      decoration:
                                                          InputDecoration(
                                                        labelText:
                                                            'Masukkan Status',
                                                        filled: true,
                                                        fillColor: Colors
                                                            .blueGrey[50],
                                                        border:
                                                            OutlineInputBorder(
                                                          borderRadius:
                                                              BorderRadius
                                                                  .circular(16),
                                                          borderSide:
                                                              BorderSide.none,
                                                        ),
                                                        focusedBorder:
                                                            OutlineInputBorder(
                                                          borderRadius:
                                                              BorderRadius
                                                                  .circular(16),
                                                          borderSide:
                                                              const BorderSide(
                                                            color: Colors
                                                                .blueAccent,
                                                            width: 2,
                                                          ),
                                                        ),
                                                        labelStyle:
                                                            const TextStyle(
                                                                color: Colors
                                                                    .blueGrey),
                                                      ),
                                                      onChanged: (value) {
                                                        newStatus = value;
                                                      },
                                                    ),
                                                    const SizedBox(height: 20),
                                                    Row(
                                                      mainAxisAlignment:
                                                          MainAxisAlignment.end,
                                                      children: [
                                                        TextButton(
                                                          onPressed: () =>
                                                              Navigator.pop(
                                                                  dialogContext),
                                                          child: const Text(
                                                            'Batal',
                                                          ),
                                                        ),
                                                        const SizedBox(
                                                            width: 12),
                                                        ElevatedButton(
                                                          onPressed: () async {
                                                            final screeningId =
                                                                widget.screening
                                                                    .id;
                                                            if (screeningId ==
                                                                null) {
                                                              return;
                                                            }
                                                            final result =
                                                                await context
                                                                    .read<
                                                                        ScreeningCubit>()
                                                                    .updateScreeningStatus(
                                                                      screeningId,
                                                                      newStatus,
                                                                    );
                                                            if (!dialogContext
                                                                .mounted) {
                                                              return;
                                                            }
                                                            Navigator.pop(
                                                                dialogContext);
                                                            if (!mounted) {
                                                              return;
                                                            }
                                                            result.fold(
                                                              (failure) {
                                                                ScaffoldMessenger.of(
                                                                        context)
                                                                    .showSnackBar(
                                                                  SnackBar(
                                                                    content:
                                                                        Text(
                                                                      'Gagal memperbarui status: ${failure.properties.first}',
                                                                    ),
                                                                    backgroundColor:
                                                                        Colors
                                                                            .redAccent,
                                                                  ),
                                                                );
                                                              },
                                                              (_) {
                                                                ScaffoldMessenger.of(
                                                                        context)
                                                                    .showSnackBar(
                                                                  const SnackBar(
                                                                    content:
                                                                        Text(
                                                                      'Status berhasil diperbarui',
                                                                    ),
                                                                  ),
                                                                );
                                                                setState(() {
                                                                  status =
                                                                      newStatus;
                                                                });
                                                              },
                                                            );
                                                          },
                                                          child: const Text(
                                                              'Simpan'),
                                                        ),
                                                      ],
                                                    ),
                                                  ],
                                                ),
                                              ),
                                            );
                                          },
                                        );
                                      }
                                    : null,
                              ),
                              const SizedBox(height: 18),
                              Divider(
                                height: 1,
                                thickness: 1.2,
                                color:
                                    theme.colorScheme.primary.withOpacity(0.15),
                              ),
                              const SizedBox(height: 18),
                              if (context.isTabletOrDesktop)
                                Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Expanded(child: personalAndVitals),
                                    const SizedBox(width: 28),
                                    Expanded(child: medicalAndSymptoms),
                                  ],
                                )
                              else ...[
                                personalAndVitals,
                                const SizedBox(height: 18),
                                Divider(
                                  height: 1,
                                  thickness: 1.2,
                                  color: theme.colorScheme.primary
                                      .withOpacity(0.15),
                                ),
                                const SizedBox(height: 18),
                                medicalAndSymptoms,
                              ],
                              const SizedBox(height: 24),
                              Container(
                                width: double.infinity,
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(16),
                                  gradient: LinearGradient(
                                    colors: [
                                      theme.colorScheme.primary,
                                      theme.colorScheme.secondary,
                                    ],
                                  ),
                                ),
                                child: MaterialButton(
                                  onPressed: () => Navigator.pop(context),
                                  child: const Text(
                                    'Kembali',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.bold,
                                      letterSpacing: 1.1,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          );
                        },
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
