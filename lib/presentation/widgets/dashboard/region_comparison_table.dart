import 'package:flutter/material.dart';
import 'package:tbc_screening_app/data/models/region_summary_model.dart';

enum _RegionSortField { name, total, target, attainment, suspected, contact }

/// Admin leaderboard comparing Puskesmas or Desa screening attainment and risk counts.
class RegionComparisonTable extends StatefulWidget {
  final List<RegionSummaryRow> puskesmasRows;
  final List<RegionSummaryRow> desaRows;
  final ValueChanged<String> onSelectPuskesmas;
  final void Function(String desaName, String? puskesmasName) onSelectDesa;

  const RegionComparisonTable({
    super.key,
    required this.puskesmasRows,
    required this.desaRows,
    required this.onSelectPuskesmas,
    required this.onSelectDesa,
  });

  @override
  State<RegionComparisonTable> createState() => _RegionComparisonTableState();
}

class _RegionComparisonTableState extends State<RegionComparisonTable> {
  bool _showDesa = false;
  bool _expanded = false;
  _RegionSortField _sortField = _RegionSortField.attainment;
  bool _sortAscending = false;

  List<RegionSummaryRow> get _sortedRows {
    final base = List<RegionSummaryRow>.from(
      _showDesa ? widget.desaRows : widget.puskesmasRows,
    );
    base.sort((a, b) {
      final int cmp = switch (_sortField) {
        _RegionSortField.name =>
          a.name.toLowerCase().compareTo(b.name.toLowerCase()),
        _RegionSortField.total => a.totalScreened.compareTo(b.totalScreened),
        _RegionSortField.target => a.target.compareTo(b.target),
        _RegionSortField.attainment =>
          a.attainmentPercent.compareTo(b.attainmentPercent),
        _RegionSortField.suspected =>
          a.suspectedCount.compareTo(b.suspectedCount),
        _RegionSortField.contact =>
          a.contactWithSymptomsCount.compareTo(b.contactWithSymptomsCount),
      };
      return _sortAscending ? cmp : -cmp;
    });
    return base;
  }

  void _onSort(_RegionSortField field, bool ascending) {
    setState(() {
      _sortField = field;
      _sortAscending = ascending;
    });
  }

  Color _attainmentColor(double pct) {
    if (pct >= 80) return Colors.green;
    if (pct >= 50) return Colors.orange;
    return Colors.redAccent;
  }

  @override
  Widget build(BuildContext context) {
    final rows = _sortedRows;

    return Card(
      elevation: 3,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      color: Colors.white,
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 12,
              runSpacing: 10,
              children: [
                const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.leaderboard_rounded,
                        color: Color(0xFF2F6BFF), size: 22),
                    SizedBox(width: 8),
                    Text(
                      'Perbandingan Capaian Wilayah',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                        color: Color(0xFF222B45),
                      ),
                    ),
                  ],
                ),
                Wrap(
                  spacing: 8,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    ChoiceChip(
                      label: const Text('Puskesmas'),
                      selected: !_showDesa,
                      showCheckmark: false,
                      onSelected: (_) => setState(() => _showDesa = false),
                    ),
                    ChoiceChip(
                      label: const Text('Desa'),
                      selected: _showDesa,
                      showCheckmark: false,
                      onSelected: (_) => setState(() => _showDesa = true),
                    ),
                    TextButton.icon(
                      icon: Icon(
                        _expanded
                            ? Icons.keyboard_arrow_up_rounded
                            : Icons.keyboard_arrow_down_rounded,
                      ),
                      label: Text(_expanded ? 'Sembunyikan' : 'Tampilkan (${rows.length})'),
                      onPressed: () => setState(() => _expanded = !_expanded),
                    ),
                  ],
                ),
              ],
            ),
            if (_expanded) ...[
              const SizedBox(height: 12),
              if (rows.isEmpty)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 16),
                  child: Center(
                    child: Text(
                      'Belum ada data wilayah untuk ditampilkan.',
                      style: TextStyle(color: Colors.black54),
                    ),
                  ),
                )
              else
                LayoutBuilder(
                  builder: (context, constraints) {
                    return SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: ConstrainedBox(
                        constraints:
                            BoxConstraints(minWidth: constraints.maxWidth),
                        child: DataTable(
                          sortColumnIndex: _sortField.index,
                          sortAscending: _sortAscending,
                          headingRowColor: WidgetStateProperty.all(
                            const Color(0xFFF6F8FB),
                          ),
                          columns: [
                            DataColumn(
                              label: Text(
                                _showDesa ? 'Desa' : 'Puskesmas',
                                style: const TextStyle(
                                    fontWeight: FontWeight.bold),
                              ),
                              onSort: (_, asc) =>
                                  _onSort(_RegionSortField.name, asc),
                            ),
                            DataColumn(
                              numeric: true,
                              label: const Text('Total',
                                  style:
                                      TextStyle(fontWeight: FontWeight.bold)),
                              onSort: (_, asc) =>
                                  _onSort(_RegionSortField.total, asc),
                            ),
                            DataColumn(
                              numeric: true,
                              label: const Text('Target',
                                  style:
                                      TextStyle(fontWeight: FontWeight.bold)),
                              onSort: (_, asc) =>
                                  _onSort(_RegionSortField.target, asc),
                            ),
                            DataColumn(
                              label: const Text('Capaian %',
                                  style:
                                      TextStyle(fontWeight: FontWeight.bold)),
                              onSort: (_, asc) =>
                                  _onSort(_RegionSortField.attainment, asc),
                            ),
                            DataColumn(
                              numeric: true,
                              label: const Text('Suspek',
                                  style:
                                      TextStyle(fontWeight: FontWeight.bold)),
                              onSort: (_, asc) =>
                                  _onSort(_RegionSortField.suspected, asc),
                            ),
                            DataColumn(
                              numeric: true,
                              label: const Text('Kontak + Gejala',
                                  style:
                                      TextStyle(fontWeight: FontWeight.bold)),
                              onSort: (_, asc) =>
                                  _onSort(_RegionSortField.contact, asc),
                            ),
                          ],
                          rows: rows.map((row) {
                            final pct = row.attainmentPercent;
                            final color = _attainmentColor(pct);
                            return DataRow(
                              onSelectChanged: (_) {
                                if (_showDesa) {
                                  widget.onSelectDesa(row.name, row.parentName);
                                } else {
                                  widget.onSelectPuskesmas(row.name);
                                }
                              },
                              cells: [
                                DataCell(
                                  Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        row.name,
                                        style: const TextStyle(
                                          fontWeight: FontWeight.w600,
                                          color: Color(0xFF222B45),
                                        ),
                                      ),
                                      if (_showDesa &&
                                          row.parentName != null &&
                                          row.parentName!.isNotEmpty)
                                        Text(
                                          row.parentName!,
                                          style: const TextStyle(
                                            fontSize: 11,
                                            color: Colors.black54,
                                          ),
                                        ),
                                    ],
                                  ),
                                ),
                                DataCell(Text('${row.totalScreened}')),
                                DataCell(Text('${row.target}')),
                                DataCell(
                                  Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      SizedBox(
                                        width: 70,
                                        child: ClipRRect(
                                          borderRadius:
                                              BorderRadius.circular(6),
                                          child: LinearProgressIndicator(
                                            value: row.target <= 0
                                                ? 0
                                                : (row.totalScreened /
                                                        row.target)
                                                    .clamp(0.0, 1.0),
                                            minHeight: 7,
                                            backgroundColor:
                                                color.withOpacity(0.14),
                                            valueColor:
                                                AlwaysStoppedAnimation<Color>(
                                                    color),
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      Text(
                                        '${pct.toStringAsFixed(1)}%',
                                        style: TextStyle(
                                          fontWeight: FontWeight.bold,
                                          fontSize: 12,
                                          color: color,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                DataCell(
                                  Text(
                                    '${row.suspectedCount}',
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      color: row.suspectedCount > 0
                                          ? Colors.redAccent
                                          : Colors.black87,
                                    ),
                                  ),
                                ),
                                DataCell(
                                  Text(
                                    '${row.contactWithSymptomsCount}',
                                    style: TextStyle(
                                      fontWeight: FontWeight.w600,
                                      color: row.contactWithSymptomsCount > 0
                                          ? Colors.deepOrange
                                          : Colors.black87,
                                    ),
                                  ),
                                ),
                              ],
                            );
                          }).toList(),
                        ),
                      ),
                    );
                  },
                ),
            ],
          ],
        ),
      ),
    );
  }
}
