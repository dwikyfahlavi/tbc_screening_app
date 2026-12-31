import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:tbc_screening_app/data/models/screening_model.dart';
import 'package:tbc_screening_app/presentation/cubit/dashboard/dashboard_state.dart';

/// Sortable, paginated desktop data table for screening records.
class ScreeningDataTable extends StatefulWidget {
  final List<ScreeningModel> screenings;
  final ScreeningSortColumn sortColumn;
  final bool sortAscending;
  final void Function(ScreeningSortColumn column, bool ascending) onSort;
  final ValueChanged<ScreeningModel> onSelect;
  final ValueChanged<ScreeningModel> onOpenFullDetail;
  final bool enableSelection;
  final Set<String> selectedIds;
  final void Function(String id, bool selected)? onToggleSelect;

  const ScreeningDataTable({
    super.key,
    required this.screenings,
    required this.sortColumn,
    required this.sortAscending,
    required this.onSort,
    required this.onSelect,
    required this.onOpenFullDetail,
    this.enableSelection = false,
    this.selectedIds = const {},
    this.onToggleSelect,
  });

  @override
  State<ScreeningDataTable> createState() => _ScreeningDataTableState();
}

class _ScreeningDataTableState extends State<ScreeningDataTable> {
  static const List<int> _pageSizes = [5, 10, 20, 50];
  int _rowsPerPage = 10;

  int? get _sortColumnIndex {
    switch (widget.sortColumn) {
      case ScreeningSortColumn.name:
        return 0;
      case ScreeningSortColumn.desa:
        return 2;
      case ScreeningSortColumn.screeningDate:
        return 3;
      case ScreeningSortColumn.status:
        return 4;
    }
  }

  @override
  Widget build(BuildContext context) {
    final dataSource = _ScreeningDataSource(
      screenings: widget.screenings,
      onSelect: widget.onSelect,
      onOpenFullDetail: widget.onOpenFullDetail,
      enableSelection: widget.enableSelection,
      selectedIds: widget.selectedIds,
      onToggleSelect: widget.onToggleSelect,
    );

    return Card(
      elevation: 3,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      clipBehavior: Clip.antiAlias,
      color: Colors.white,
      child: LayoutBuilder(
        builder: (context, constraints) {
          return SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: ConstrainedBox(
              constraints: BoxConstraints(minWidth: constraints.maxWidth),
              child: SizedBox(
                width: constraints.maxWidth < 960 ? 960 : constraints.maxWidth,
                child: PaginatedDataTable(
                  showCheckboxColumn: widget.enableSelection,
                  sortColumnIndex: _sortColumnIndex,
                  sortAscending: widget.sortAscending,
                  rowsPerPage: _rowsPerPage,
                  availableRowsPerPage: _pageSizes,
                  onRowsPerPageChanged: (value) {
                    if (value != null && _pageSizes.contains(value)) {
                      setState(() => _rowsPerPage = value);
                    }
                  },
                  columnSpacing: 18,
                  horizontalMargin: 20,
                  headingRowColor: WidgetStateProperty.all(
                    const Color(0xFFF6F8FB),
                  ),
                  columns: [
                    DataColumn(
                      label: const Text('Nama',
                          style: TextStyle(fontWeight: FontWeight.bold)),
                      onSort: (_, ascending) =>
                          widget.onSort(ScreeningSortColumn.name, ascending),
                    ),
                    const DataColumn(
                      label: Text('NIK',
                          style: TextStyle(fontWeight: FontWeight.bold)),
                    ),
                    DataColumn(
                      label: const Text('Desa / PKM',
                          style: TextStyle(fontWeight: FontWeight.bold)),
                      onSort: (_, ascending) =>
                          widget.onSort(ScreeningSortColumn.desa, ascending),
                    ),
                    DataColumn(
                      label: const Text('Tanggal',
                          style: TextStyle(fontWeight: FontWeight.bold)),
                      onSort: (_, ascending) => widget.onSort(
                          ScreeningSortColumn.screeningDate, ascending),
                    ),
                    DataColumn(
                      label: const Text('Status',
                          style: TextStyle(fontWeight: FontWeight.bold)),
                      onSort: (_, ascending) =>
                          widget.onSort(ScreeningSortColumn.status, ascending),
                    ),
                    const DataColumn(
                      label: Text('Kontak',
                          style: TextStyle(fontWeight: FontWeight.bold)),
                    ),
                    const DataColumn(
                      label: Text('Pemeriksa',
                          style: TextStyle(fontWeight: FontWeight.bold)),
                    ),
                    const DataColumn(
                      label: Text('Aksi',
                          style: TextStyle(fontWeight: FontWeight.bold)),
                    ),
                  ],
                  source: dataSource,
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _ScreeningDataSource extends DataTableSource {
  final List<ScreeningModel> screenings;
  final ValueChanged<ScreeningModel> onSelect;
  final ValueChanged<ScreeningModel> onOpenFullDetail;
  final bool enableSelection;
  final Set<String> selectedIds;
  final void Function(String id, bool selected)? onToggleSelect;
  static final DateFormat _dateFormat = DateFormat('dd MMM yyyy', 'id_ID');

  _ScreeningDataSource({
    required this.screenings,
    required this.onSelect,
    required this.onOpenFullDetail,
    this.enableSelection = false,
    this.selectedIds = const {},
    this.onToggleSelect,
  });

  bool _hasContact(ScreeningModel s) =>
      s.contactHistoryTBC || s.contactHistoryTBCRO;

  bool _hasSymptoms(ScreeningModel s) =>
      s.cough ||
      s.weightLoss ||
      s.unexplainedFever ||
      s.bodyWeakness ||
      s.nightSweats ||
      s.shortnessOfBreath ||
      s.swollenLymphNodes;

  @override
  DataRow? getRow(int index) {
    if (index >= screenings.length) return null;
    final s = screenings[index];
    final isSuspected = s.suspectedTBC;
    final statusColor = isSuspected ? Colors.redAccent : Colors.green;
    final hasContact = _hasContact(s);
    final hasSymptoms = _hasSymptoms(s);
    final contactColor = hasSymptoms ? Colors.deepOrange : Colors.teal;

    final id = s.id;
    final isSelected =
        enableSelection && id != null && selectedIds.contains(id);

    return DataRow.byIndex(
      index: index,
      selected: isSelected,
      onSelectChanged: (checked) {
        if (enableSelection && id != null && onToggleSelect != null) {
          onToggleSelect!(id, checked ?? !isSelected);
        } else {
          onSelect(s);
        }
      },
      cells: [
        DataCell(
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 160),
            child: Text(
              s.name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontWeight: FontWeight.w600,
                color: Color(0xFF222B45),
              ),
            ),
          ),
        ),
        DataCell(
          Text(
            s.nik,
            style: const TextStyle(fontSize: 12.5, color: Colors.black87),
          ),
        ),
        DataCell(
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 160),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  s.desa,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                      fontSize: 12.5, fontWeight: FontWeight.w600),
                ),
                if (s.puskesmas != null && s.puskesmas!.isNotEmpty)
                  Text(
                    s.puskesmas!,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 11, color: Colors.black54),
                  ),
              ],
            ),
          ),
        ),
        DataCell(
          Text(
            _dateFormat.format(s.screeningDate),
            style: const TextStyle(fontSize: 12.5),
          ),
        ),
        DataCell(
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: statusColor.withOpacity(0.12),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: statusColor.withOpacity(0.35)),
            ),
            child: Text(
              isSuspected ? 'Suspek TBC' : 'Aman',
              style: TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.bold,
                color: statusColor,
              ),
            ),
          ),
        ),
        DataCell(
          hasContact
              ? Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: contactColor.withOpacity(0.12),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    hasSymptoms ? 'Dgn Gejala' : 'Tanpa Gejala',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: contactColor,
                    ),
                  ),
                )
              : const Text('—', style: TextStyle(color: Colors.black38)),
        ),
        DataCell(
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 130),
            child: Text(
              s.examinerName,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 12.5),
            ),
          ),
        ),
        DataCell(
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              IconButton(
                tooltip: 'Pratinjau Cepat',
                icon: const Icon(Icons.visibility_outlined,
                    size: 19, color: Color(0xFF2F6BFF)),
                onPressed: () => onSelect(s),
              ),
              IconButton(
                tooltip: 'Buka Halaman Penuh',
                icon: const Icon(Icons.open_in_new_rounded,
                    size: 18, color: Colors.blueGrey),
                onPressed: () => onOpenFullDetail(s),
              ),
            ],
          ),
        ),
      ],
    );
  }

  @override
  bool get isRowCountApproximate => false;

  @override
  int get rowCount => screenings.length;

  @override
  int get selectedRowCount => 0;
}
