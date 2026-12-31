import 'dart:typed_data';

import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:tbc_screening_app/data/models/screening_model.dart';

/// Pure-Dart PDF generator and cross-platform print/download helper.
class ScreeningPdfExporter {
  const ScreeningPdfExporter._();

  static final DateFormat _dateFmt = DateFormat('dd MMM yyyy', 'id_ID');
  static final DateFormat _fileTimestamp = DateFormat('yyyyMMdd_HHmmss');

  /// Builds a PDF referral letter (*Surat Rujukan Skrining TBC*) for [s].
  static Future<Uint8List> buildReferralPdfBytes(ScreeningModel s) async {
    final doc = pw.Document();
    final isMale = s.gender.toLowerCase() == 'male' ||
        s.gender.toLowerCase() == 'laki-laki';
    final bmiCat = isMale ? s.bmiCategoryMale : s.bmiCategoryFemale;

    final risks = <String>[
      if (s.contactHistoryTBC) 'Riwayat Kontak TBC',
      if (s.contactHistoryTBCRO) 'Riwayat Kontak TBC RO',
      if (s.diagnosedBeforeTBC) 'Pernah Diagnosa TBC',
      if (s.diagnosedBeforeTBCRO) 'Pernah Diagnosa TBC RO',
      if (s.everTreatedTBC) 'Pernah Berobat TBC',
      if (s.incompleteTBCtreatment) 'Pengobatan Tidak Tuntas',
      if (s.malnutrition) 'Malnutrisi',
      if (s.smokerPassiveSmoker) 'Perokok / Perokok Pasif',
      if (s.diabetesHistory) 'Riwayat Diabetes',
      if (s.elderly) 'Lansia',
      if (s.pregnantWoman) 'Ibu Hamil',
    ];

    final symptoms = <String>[
      if (s.cough) 'Batuk',
      if (s.weightLoss) 'Penurunan Berat Badan',
      if (s.unexplainedFever) 'Demam Tanpa Sebab Jelas',
      if (s.bodyWeakness) 'Lemas / Lesu',
      if (s.nightSweats) 'Berkeringat Malam Hari',
      if (s.shortnessOfBreath) 'Sesak Napas',
      if (s.swollenLymphNodes) 'Pembesaran Kelenjar Getah Bening',
      if (s.otherSymptoms != null && s.otherSymptoms!.trim().isNotEmpty)
        s.otherSymptoms!.trim(),
    ];

    doc.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(32),
        build: (pw.Context context) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Container(
                padding: const pw.EdgeInsets.all(14),
                decoration: pw.BoxDecoration(
                  color: PdfColors.blue50,
                  border: pw.Border.all(color: PdfColors.blue400),
                  borderRadius: pw.BorderRadius.circular(6),
                ),
                child: pw.Row(
                  mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                  children: [
                    pw.Column(
                      crossAxisAlignment: pw.CrossAxisAlignment.start,
                      children: [
                        pw.Text(
                          'SURAT HASIL & RUJUKAN SKRINING TBC',
                          style: pw.TextStyle(
                            fontSize: 15,
                            fontWeight: pw.FontWeight.bold,
                            color: PdfColors.blue900,
                          ),
                        ),
                        pw.SizedBox(height: 4),
                        pw.Text(
                          'Puskesmas: ${s.puskesmas ?? "-"}  |  Desa: ${s.desa}',
                          style: const pw.TextStyle(fontSize: 10),
                        ),
                      ],
                    ),
                    pw.Container(
                      padding: const pw.EdgeInsets.symmetric(
                          horizontal: 10, vertical: 6),
                      decoration: pw.BoxDecoration(
                        color: s.suspectedTBC
                            ? PdfColors.red100
                            : PdfColors.green100,
                        borderRadius: pw.BorderRadius.circular(4),
                      ),
                      child: pw.Text(
                        s.suspectedTBC ? 'TERDUGA TBC' : 'BUKAN TERDUGA TBC',
                        style: pw.TextStyle(
                          fontSize: 10,
                          fontWeight: pw.FontWeight.bold,
                          color: s.suspectedTBC
                              ? PdfColors.red900
                              : PdfColors.green900,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              pw.SizedBox(height: 18),
              pw.Text(
                'Identitas Peserta',
                style: pw.TextStyle(
                    fontSize: 12, fontWeight: pw.FontWeight.bold),
              ),
              pw.Divider(),
              _kvRow('Nama Lengkap', s.name),
              _kvRow('NIK', s.nik),
              _kvRow('Tanggal Lahir / Gender',
                  '${_dateFmt.format(s.dateOfBirth)} (${isMale ? "Laki-laki" : "Perempuan"})'),
              _kvRow('No. Telepon / Email', '${s.phoneNumber} / ${s.email}'),
              _kvRow('Alamat', s.address),
              _kvRow('Pekerjaan', s.occupation),
              pw.SizedBox(height: 14),
              pw.Text(
                'Tanda Vital & Antropometri',
                style: pw.TextStyle(
                    fontSize: 12, fontWeight: pw.FontWeight.bold),
              ),
              pw.Divider(),
              _kvRow('Suhu Tubuh / Tekanan Darah',
                  '${s.temperature} °C  |  ${s.bloodPressure} MmHg'),
              _kvRow('Berat / Tinggi / IMT',
                  '${s.weight} kg  |  ${s.height} cm  |  ${s.bmi.toStringAsFixed(2)} ($bmiCat)'),
              pw.SizedBox(height: 14),
              pw.Text(
                'Riwayat Medis & Gejala',
                style: pw.TextStyle(
                    fontSize: 12, fontWeight: pw.FontWeight.bold),
              ),
              pw.Divider(),
              _kvRow('Status Skrining', s.status),
              _kvRow('Faktor Risiko',
                  risks.isEmpty ? 'Tidak ada' : risks.join(', ')),
              _kvRow('Gejala Tercatat',
                  symptoms.isEmpty ? 'Tidak ada' : symptoms.join(', ')),
              if (s.participantType == 'Anak')
                _kvRow('Tipe Peserta', 'Anak (Skoring TB Anak)'),
              pw.Spacer(),
              pw.Divider(),
              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: [
                      pw.Text(
                        'Tanggal Skrining: ${_dateFmt.format(s.screeningDate)}',
                        style: const pw.TextStyle(fontSize: 10),
                      ),
                      pw.SizedBox(height: 4),
                      pw.Text(
                        'Dicetak dari TBC Screening App',
                        style: const pw.TextStyle(
                            fontSize: 9, color: PdfColors.grey600),
                      ),
                    ],
                  ),
                  pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.end,
                    children: [
                      pw.Text('Pemeriksa,',
                          style: const pw.TextStyle(fontSize: 10)),
                      pw.SizedBox(height: 28),
                      pw.Text(
                        s.examinerName,
                        style: pw.TextStyle(
                            fontSize: 10, fontWeight: pw.FontWeight.bold),
                      ),
                      pw.Text(
                        s.examinerEmail,
                        style: const pw.TextStyle(
                            fontSize: 9, color: PdfColors.grey700),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          );
        },
      ),
    );

    return doc.save();
  }

  /// Builds a multi-row summary report PDF for [screenings].
  static Future<Uint8List> buildSummaryReportPdfBytes(
    List<ScreeningModel> screenings, {
    String? subtitle,
  }) async {
    final doc = pw.Document();
    final suspectedCount = screenings.where((s) => s.suspectedTBC).length;
    final safeCount = screenings.length - suspectedCount;

    doc.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4.landscape,
        margin: const pw.EdgeInsets.all(24),
        build: (pw.Context context) {
          return [
            pw.Text(
              'LAPORAN REKAPITULASI SKRINING TBC',
              style: pw.TextStyle(
                fontSize: 16,
                fontWeight: pw.FontWeight.bold,
                color: PdfColors.blue900,
              ),
            ),
            pw.SizedBox(height: 4),
            pw.Text(
              'Dicetak: ${_dateFmt.format(DateTime.now())}${subtitle != null ? "  |  $subtitle" : ""}',
              style: const pw.TextStyle(fontSize: 10, color: PdfColors.grey700),
            ),
            pw.SizedBox(height: 10),
            pw.Row(
              children: [
                _kpiBox('Total Diskrining', '${screenings.length}'),
                pw.SizedBox(width: 12),
                _kpiBox('Terduga TBC', '$suspectedCount'),
                pw.SizedBox(width: 12),
                _kpiBox('Bukan Terduga', '$safeCount'),
              ],
            ),
            pw.SizedBox(height: 14),
            pw.TableHelper.fromTextArray(
              headerStyle: pw.TextStyle(
                fontSize: 9,
                fontWeight: pw.FontWeight.bold,
                color: PdfColors.white,
              ),
              headerDecoration: const pw.BoxDecoration(color: PdfColors.blue700),
              cellStyle: const pw.TextStyle(fontSize: 8.5),
              cellPadding:
                  const pw.EdgeInsets.symmetric(horizontal: 6, vertical: 4),
              headers: const [
                'No',
                'Nama',
                'NIK',
                'Desa',
                'Puskesmas',
                'Tanggal',
                'Status',
                'Pemeriksa',
              ],
              data: List.generate(screenings.length, (i) {
                final s = screenings[i];
                return [
                  '${i + 1}',
                  s.name,
                  s.nik,
                  s.desa,
                  s.puskesmas ?? '-',
                  _dateFmt.format(s.screeningDate),
                  s.status,
                  s.examinerName,
                ];
              }),
            ),
          ];
        },
      ),
    );

    return doc.save();
  }

  static pw.Widget _kvRow(String label, String value) {
    return pw.Padding(
      padding: const pw.EdgeInsets.symmetric(vertical: 3),
      child: pw.Row(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.SizedBox(
            width: 165,
            child: pw.Text(
              label,
              style:
                  const pw.TextStyle(fontSize: 10, color: PdfColors.grey700),
            ),
          ),
          pw.Expanded(
            child: pw.Text(
              value.isEmpty ? '-' : value,
              style:
                  pw.TextStyle(fontSize: 10, fontWeight: pw.FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }

  static pw.Widget _kpiBox(String label, String value) {
    return pw.Container(
      padding: const pw.EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: pw.BoxDecoration(
        color: PdfColors.grey100,
        borderRadius: pw.BorderRadius.circular(4),
        border: pw.Border.all(color: PdfColors.grey300),
      ),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Text(label,
              style:
                  const pw.TextStyle(fontSize: 8.5, color: PdfColors.grey700)),
          pw.Text(
            value,
            style: pw.TextStyle(fontSize: 13, fontWeight: pw.FontWeight.bold),
          ),
        ],
      ),
    );
  }

  /// Opens browser print dialog / native print-share sheet for a referral PDF.
  static Future<void> printReferralPdf(ScreeningModel screening) async {
    final bytes = await buildReferralPdfBytes(screening);
    final fileName =
        'rujukan_tbc_${screening.nik}_${_fileTimestamp.format(DateTime.now())}.pdf';
    await Printing.layoutPdf(
      name: fileName,
      onLayout: (_) async => bytes,
    );
  }

  /// Opens browser print dialog / native print-share sheet for a summary report.
  static Future<void> printSummaryReportPdf(
    List<ScreeningModel> screenings, {
    String? subtitle,
  }) async {
    final bytes =
        await buildSummaryReportPdfBytes(screenings, subtitle: subtitle);
    final fileName =
        'laporan_skrining_tbc_${_fileTimestamp.format(DateTime.now())}.pdf';
    await Printing.layoutPdf(
      name: fileName,
      onLayout: (_) async => bytes,
    );
  }
}
