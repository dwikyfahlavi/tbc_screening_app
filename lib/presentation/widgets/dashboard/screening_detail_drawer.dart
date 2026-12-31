import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:tbc_screening_app/core/utils/screening_pdf_exporter.dart';
import 'package:tbc_screening_app/data/models/screening_model.dart';
import 'package:tbc_screening_app/presentation/widgets/responsive_container.dart';

/// Slide-over Master-Detail panel for quick screening inspection on desktop.
class ScreeningDetailPanel extends StatelessWidget {
  final ScreeningModel screening;
  final VoidCallback onOpenFullDetail;

  const ScreeningDetailPanel({
    super.key,
    required this.screening,
    required this.onOpenFullDetail,
  });

  static final DateFormat _dateFmt = DateFormat('dd MMM yyyy', 'id_ID');

  /// Opens the panel sliding smoothly from the right edge of the viewport.
  static Future<void> showAsDrawer(
    BuildContext context, {
    required ScreeningModel screening,
    required VoidCallback onOpenFullDetail,
  }) {
    return showGeneralDialog<void>(
      context: context,
      barrierDismissible: true,
      barrierLabel: 'Tutup panel detail',
      barrierColor: Colors.black45,
      transitionDuration: const Duration(milliseconds: 240),
      pageBuilder: (dialogContext, _, __) {
        return Align(
          alignment: Alignment.centerRight,
          child: Material(
            elevation: 16,
            color: Colors.white,
            child: SizedBox(
              width: 440,
              height: double.infinity,
              child: ScreeningDetailPanel(
                screening: screening,
                onOpenFullDetail: () {
                  Navigator.of(dialogContext).pop();
                  onOpenFullDetail();
                },
              ),
            ),
          ),
        );
      },
      transitionBuilder: (context, animation, _, child) {
        final offset = Tween<Offset>(
          begin: const Offset(1.0, 0.0),
          end: Offset.zero,
        ).animate(CurvedAnimation(parent: animation, curve: Curves.easeOutCubic));
        return SlideTransition(position: offset, child: child);
      },
    );
  }

  /// Generates a plain-text, print/copy-friendly summary of [s].
  static String buildPlainTextSummary(ScreeningModel s) {
    final isMale = s.gender.toLowerCase() == 'male';
    final bmiCat = isMale ? s.bmiCategoryMale : s.bmiCategoryFemale;
    final positiveRisks = _collectRisks(s);
    final positiveSymptoms = _collectSymptoms(s);

    final buf = StringBuffer()
      ..writeln('RINGKASAN SKRINING TBC')
      ..writeln('================================')
      ..writeln('Nama           : ${s.name}')
      ..writeln('NIK            : ${s.nik}')
      ..writeln('Tanggal Lahir  : ${_dateFmt.format(s.dateOfBirth)} (${isMale ? "Laki-laki" : "Perempuan"})')
      ..writeln('No. Telepon    : ${s.phoneNumber}')
      ..writeln('Email          : ${s.email}')
      ..writeln('Alamat         : ${s.address}')
      ..writeln('Desa / PKM     : ${s.desa}${s.puskesmas != null ? " / ${s.puskesmas}" : ""}')
      ..writeln('--------------------------------')
      ..writeln('Suhu / TD      : ${s.temperature} °C | ${s.bloodPressure}')
      ..writeln('BB / TB / IMT  : ${s.weight} kg | ${s.height} cm | ${s.bmi.toStringAsFixed(2)} ($bmiCat)')
      ..writeln('--------------------------------')
      ..writeln('Status         : ${s.status}')
      ..writeln('Terduga TBC    : ${s.suspectedTBC ? "Ya" : "Tidak"}')
      ..writeln('Faktor Risiko  : ${positiveRisks.isEmpty ? "Tidak ada" : positiveRisks.join(", ")}')
      ..writeln('Gejala         : ${positiveSymptoms.isEmpty ? "Tidak ada" : positiveSymptoms.join(", ")}')
      ..writeln('--------------------------------')
      ..writeln('Tanggal Skrining: ${_dateFmt.format(s.screeningDate)}')
      ..writeln('Pemeriksa       : ${s.examinerName} (${s.examinerEmail})');
    return buf.toString();
  }

  /// Opens a dialog displaying a formatted summary ready to copy or print.
  static Future<void> showPrintableSummaryDialog(
    BuildContext context,
    ScreeningModel screening,
  ) {
    final summary = buildPlainTextSummary(screening);
    return showDialog<void>(
      context: context,
      builder: (dialogContext) => ResponsiveDialog(
        maxWidth: 520,
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(Icons.summarize_outlined,
                      color: Color(0xFF2F6BFF)),
                  const SizedBox(width: 10),
                  const Expanded(
                    child: Text(
                      'Ringkasan Skrining',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF222B45),
                      ),
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () => Navigator.of(dialogContext).pop(),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Flexible(
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF6F8FB),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.blueGrey.withOpacity(0.18)),
                  ),
                  child: SingleChildScrollView(
                    child: SelectableText(
                      summary,
                      style: const TextStyle(
                        fontFamily: 'monospace',
                        fontSize: 12.5,
                        height: 1.45,
                        color: Color(0xFF222B45),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  OutlinedButton(
                    onPressed: () => Navigator.of(dialogContext).pop(),
                    child: const Text('Tutup'),
                  ),
                  const SizedBox(width: 10),
                  ElevatedButton.icon(
                    icon: const Icon(Icons.copy_rounded, size: 18),
                    label: const Text('Salin Ringkasan'),
                    onPressed: () async {
                      await Clipboard.setData(ClipboardData(text: summary));
                      if (!dialogContext.mounted) return;
                      Navigator.of(dialogContext).pop();
                      if (!context.mounted) return;
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Ringkasan skrining berhasil disalin'),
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

  static List<String> _collectRisks(ScreeningModel s) {
    return [
      if (s.contactHistoryTBC) 'Kontak TBC',
      if (s.contactHistoryTBCRO) 'Kontak TBC RO',
      if (s.diagnosedBeforeTBC) 'Pernah Diagnosa TBC',
      if (s.diagnosedBeforeTBCRO) 'Pernah Diagnosa TBC RO',
      if (s.everTreatedTBC) 'Pernah Berobat TBC',
      if (s.incompleteTBCtreatment) 'Pengobatan Tidak Tuntas',
      if (s.malnutrition) 'Malnutrisi',
      if (s.smokerPassiveSmoker) 'Perokok/Pasif',
      if (s.diabetesHistory) 'Diabetes',
      if (s.elderly) 'Lansia',
      if (s.pregnantWoman) 'Ibu Hamil',
    ];
  }

  static List<String> _collectSymptoms(ScreeningModel s) {
    return [
      if (s.cough) 'Batuk',
      if (s.weightLoss) 'BB Turun',
      if (s.unexplainedFever) 'Demam',
      if (s.bodyWeakness) 'Lemas',
      if (s.nightSweats) 'Keringat Malam',
      if (s.shortnessOfBreath) 'Sesak Napas',
      if (s.swollenLymphNodes) 'Pembesaran Kelenjar',
      if (s.otherSymptoms != null && s.otherSymptoms!.trim().isNotEmpty)
        s.otherSymptoms!.trim(),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final s = screening;
    final isMale = s.gender.toLowerCase() == 'male';
    final isSuspected = s.suspectedTBC;
    final statusColor = isSuspected ? Colors.redAccent : Colors.green;
    final hasContact = s.contactHistoryTBC || s.contactHistoryTBCRO;
    final hasSymptoms = s.cough ||
        s.weightLoss ||
        s.unexplainedFever ||
        s.bodyWeakness ||
        s.nightSweats ||
        s.shortnessOfBreath ||
        s.swollenLymphNodes;
    final risks = _collectRisks(s);
    final symptoms = _collectSymptoms(s);

    return SafeArea(
      child: Column(
        children: [
          // Header
          Container(
            padding: const EdgeInsets.fromLTRB(20, 18, 12, 16),
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xFF2F6BFF), Color(0xFF00C2CB)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 24,
                  backgroundColor: Colors.white24,
                  child: Icon(
                    isMale ? Icons.male_rounded : Icons.female_rounded,
                    color: Colors.white,
                    size: 28,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        s.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${_dateFmt.format(s.dateOfBirth)} • ${isMale ? "Laki-laki" : "Perempuan"}',
                        style: const TextStyle(
                          color: Colors.white70,
                          fontSize: 12.5,
                        ),
                      ),
                    ],
                  ),
                ),
                if (s.id != null && s.id!.isNotEmpty)
                  IconButton(
                    tooltip: 'Salin Tautan',
                    icon: const Icon(Icons.link_rounded, color: Colors.white),
                    onPressed: () async {
                      final link = kIsWeb
                          ? '${Uri.base.origin}/#/screening/${s.id}'
                          : '/screening/${s.id}';
                      await Clipboard.setData(ClipboardData(text: link));
                      if (!context.mounted) return;
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Tautan skrining disalin'),
                          duration: Duration(seconds: 2),
                        ),
                      );
                    },
                  ),
                IconButton(
                  tooltip: 'Tutup',
                  icon: const Icon(Icons.close, color: Colors.white),
                  onPressed: () => Navigator.of(context).pop(),
                ),
              ],
            ),
          ),
          // Action Bar
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    icon: const Icon(Icons.summarize_outlined, size: 17),
                    label: const Text('Ringkasan',
                        overflow: TextOverflow.ellipsis),
                    onPressed: () => showPrintableSummaryDialog(context, s),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: OutlinedButton.icon(
                    icon: const Icon(Icons.picture_as_pdf_outlined, size: 17),
                    label: const Text('PDF Rujukan',
                        overflow: TextOverflow.ellipsis),
                    onPressed: () =>
                        ScreeningPdfExporter.printReferralPdf(s),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: ElevatedButton.icon(
                    icon: const Icon(Icons.open_in_new_rounded, size: 17),
                    label: const Text('Detail',
                        overflow: TextOverflow.ellipsis),
                    onPressed: onOpenFullDetail,
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: 1),
          // Scrollable Body
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      _Badge(
                        label: isSuspected ? 'TERDUGA TBC' : 'BUKAN TBC',
                        color: statusColor,
                      ),
                      if (hasContact)
                        _Badge(
                          label: hasSymptoms
                              ? 'Kontak dgn Gejala'
                              : 'Kontak Tanpa Gejala',
                          color: hasSymptoms ? Colors.deepOrange : Colors.teal,
                        ),
                      if (s.participantType != null &&
                          s.participantType!.isNotEmpty)
                        _Badge(
                          label: s.participantType!,
                          color: Colors.indigo,
                        ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  // Compact Vitals Grid
                  Row(
                    children: [
                      Expanded(
                        child: _VitalBox(
                          label: 'Suhu',
                          value: '${s.temperature} °C',
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: _VitalBox(
                          label: 'TD',
                          value: s.bloodPressure,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: _VitalBox(
                          label: 'BB / TB',
                          value: '${s.weight} kg / ${s.height} cm',
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: _VitalBox(
                          label: 'IMT',
                          value: s.bmi.toStringAsFixed(2),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  _CopyableRow(label: 'NIK', value: s.nik),
                  _CopyableRow(label: 'No. Telepon', value: s.phoneNumber),
                  _CopyableRow(label: 'Email', value: s.email),
                  _CopyableRow(
                    label: 'Desa / PKM',
                    value:
                        '${s.desa}${s.puskesmas != null && s.puskesmas!.isNotEmpty ? " • ${s.puskesmas}" : ""}',
                  ),
                  _CopyableRow(label: 'Alamat', value: s.address),
                  _CopyableRow(
                    label: 'Tanggal Skrining',
                    value: _dateFmt.format(s.screeningDate),
                  ),
                  _CopyableRow(
                    label: 'Pemeriksa',
                    value: '${s.examinerName} (${s.examinerEmail})',
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'Faktor Risiko',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 13.5,
                      color: Color(0xFF222B45),
                    ),
                  ),
                  const SizedBox(height: 8),
                  risks.isEmpty
                      ? const _Badge(label: 'Tidak ada', color: Colors.blueGrey)
                      : Wrap(
                          spacing: 6,
                          runSpacing: 6,
                          children: risks
                              .map((r) => _Badge(label: r, color: Colors.orange))
                              .toList(),
                        ),
                  const SizedBox(height: 16),
                  const Text(
                    'Gejala Tercatat',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 13.5,
                      color: Color(0xFF222B45),
                    ),
                  ),
                  const SizedBox(height: 8),
                  symptoms.isEmpty
                      ? const _Badge(label: 'Tidak ada', color: Colors.green)
                      : Wrap(
                          spacing: 6,
                          runSpacing: 6,
                          children: symptoms
                              .map((sym) =>
                                  _Badge(label: sym, color: Colors.redAccent))
                              .toList(),
                        ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _VitalBox extends StatelessWidget {
  final String label;
  final String value;

  const _VitalBox({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: const Color(0xFFF6F8FB),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Colors.blueGrey.withOpacity(0.12)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(fontSize: 11, color: Colors.black54),
          ),
          const SizedBox(height: 2),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.bold,
              color: Color(0xFF222B45),
            ),
          ),
        ],
      ),
    );
  }
}

class _Badge extends StatelessWidget {
  final String label;
  final Color color;

  const _Badge({required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.12),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withOpacity(0.35)),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 11.5,
          fontWeight: FontWeight.w600,
          color: color,
        ),
      ),
    );
  }
}

class _CopyableRow extends StatelessWidget {
  final String label;
  final String value;

  const _CopyableRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 115,
            child: Text(
              label,
              style: const TextStyle(
                fontSize: 12.5,
                color: Colors.black54,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          Expanded(
            child: SelectableText(
              value.isEmpty ? '—' : value,
              style: const TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w600,
                color: Color(0xFF222B45),
              ),
            ),
          ),
          if (value.isNotEmpty)
            InkWell(
              onTap: () async {
                await Clipboard.setData(ClipboardData(text: value));
                if (!context.mounted) return;
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('$label disalin'),
                    duration: const Duration(seconds: 2),
                  ),
                );
              },
              borderRadius: BorderRadius.circular(6),
              child: const Padding(
                padding: EdgeInsets.all(4),
                child: Icon(Icons.copy_rounded,
                    size: 14, color: Colors.blueGrey),
              ),
            ),
        ],
      ),
    );
  }
}
