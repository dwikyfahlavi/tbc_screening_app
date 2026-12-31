import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tbc_screening_app/core/utils/responsive.dart';
import 'package:tbc_screening_app/data/models/tb_info_model.dart';
import 'package:tbc_screening_app/data/repositories/admin_repository.dart';
import 'package:tbc_screening_app/presentation/cubit/dashboard/dashboard_cubit.dart';
import 'package:tbc_screening_app/presentation/cubit/dashboard/dashboard_state.dart';
import 'package:tbc_screening_app/presentation/cubit/education/education_cubit.dart';
import 'package:tbc_screening_app/presentation/cubit/education/education_state.dart';
import 'package:tbc_screening_app/presentation/widgets/responsive_container.dart';
import 'package:tbc_screening_app/presentation/widgets/settings/settings_dialogs.dart';

class EducationPage extends StatefulWidget {
  const EducationPage({super.key});

  @override
  State<EducationPage> createState() => _EducationPageState();
}

class _EducationPageState extends State<EducationPage>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  final List<Tab> _tabs = const [
    Tab(text: 'Basic Information'),
    Tab(text: 'Myth & Fact'),
    Tab(text: 'FAQ'),
  ];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: _tabs.length, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('TB Education'),
        backgroundColor: Colors.white,
        elevation: 0,
        foregroundColor: Colors.black87,
        centerTitle: true,
        bottom: TabBar(
          controller: _tabController,
          tabs: _tabs,
          labelColor: Colors.blueAccent,
          unselectedLabelColor: Colors.black54,
          indicatorColor: Colors.blueAccent,
        ),
      ),
      backgroundColor: const Color(0xFFF6F8FA),
      body: TabBarView(
        controller: _tabController,
        children: const [
          _EducationTabContent(tabType: EducationTabType.basic),
          _EducationTabContent(tabType: EducationTabType.mythFact),
          _EducationTabContent(tabType: EducationTabType.faq),
        ],
      ),
    );
  }
}

enum EducationTabType { basic, mythFact, faq }

class _EducationTabContent extends StatelessWidget {
  final EducationTabType tabType;

  const _EducationTabContent({required this.tabType});

  Future<void> _editSection(BuildContext context, TbInfo section) async {
    final repo = context.read<AdminRepository>();
    final updated = await showDialog<bool>(
      context: context,
      builder: (_) => EditTbInfoDialog(repository: repo, item: section),
    );
    if (updated == true && context.mounted) {
      context.read<EducationCubit>().fetchTbInfo();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Informasi TB berhasil diperbarui!'),
          backgroundColor: Colors.green,
        ),
      );
    }
  }

  Future<void> _deleteSection(BuildContext context, TbInfo section) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => ResponsiveDialog(
        maxWidth: 420,
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Hapus Informasi TB',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),
              Text('Apakah Anda yakin ingin menghapus "${section.title}"?'),
              const SizedBox(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                    onPressed: () => Navigator.of(dialogContext).pop(false),
                    child: const Text('Batal'),
                  ),
                  const SizedBox(width: 12),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.redAccent,
                    ),
                    onPressed: () => Navigator.of(dialogContext).pop(true),
                    child: const Text('Hapus'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
    if (confirm != true || !context.mounted) return;
    await context.read<AdminRepository>().deleteTbInfo(section.id);
    if (!context.mounted) return;
    context.read<EducationCubit>().fetchTbInfo();
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Informasi TB berhasil dihapus.')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final dashState = context.watch<DashboardCubit>().state;
    final isAdmin =
        dashState is DashboardSuccess && dashState.user?.role == 'admin';

    return BlocBuilder<EducationCubit, EducationState>(
      builder: (context, state) {
        if (state is EducationInitial) {
          context.read<EducationCubit>().fetchTbInfo();
          return const Center(child: CircularProgressIndicator());
        } else if (state is EducationLoading) {
          return const Center(child: CircularProgressIndicator());
        } else if (state is EducationSuccess) {
          final tbInfo = state.tbInfo;
          // Filter sections based on tabType
          final filteredSections = _filterSections(tbInfo, tabType);

          if (filteredSections is Widget) {
            return filteredSections;
          }
          if (filteredSections.isEmpty) {
            return const Center(child: Text('No information available.'));
          }

          final cards = List<Widget>.generate(filteredSections.length, (index) {
            final section = filteredSections[index] as TbInfo;
            return _buildSection(
              context: context,
              section: section,
              isAdmin: isAdmin,
              number: '${index + 1}',
              title: section.title,
              content: section.content is List
                  ? Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: (section.content as List)
                          .map<Widget>((item) => Padding(
                                padding:
                                    const EdgeInsets.symmetric(vertical: 4),
                                child: Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Padding(
                                      padding: EdgeInsets.only(top: 6),
                                      child: Icon(Icons.circle,
                                          color: Colors.blueAccent, size: 8),
                                    ),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: Text(
                                        item.toString(),
                                        style: const TextStyle(
                                          fontSize: 15,
                                          color: Colors.black87,
                                          height: 1.5,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ))
                          .toList(),
                    )
                  : Text(
                      section.content.toString(),
                      style: const TextStyle(
                          fontSize: 15, color: Colors.black87, height: 1.5),
                    ),
              imageUrl: section.imageUrl,
              isImageLeft: index % 2 == 0,
            );
          });

          if (context.isDesktop) {
            return SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
              child: ResponsiveContainer(
                maxWidth: Responsive.dashboardMaxWidth,
                child: ResponsiveTwoColumn(
                  spacing: 20,
                  runSpacing: 20,
                  children: cards,
                ),
              ),
            );
          }

          return SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
            child: ResponsiveContainer(
              maxWidth: Responsive.formMaxWidth,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (int i = 0; i < cards.length; i++) ...[
                    cards[i],
                    if (i < cards.length - 1) const SizedBox(height: 20),
                  ],
                ],
              ),
            ),
          );
        } else if (state is EducationError) {
          return Center(
            child: Text(
              'Error: ${state.message}',
              style: const TextStyle(color: Colors.red),
            ),
          );
        }
        return const SizedBox.shrink();
      },
    );
  }

  // You should implement this function to filter sections based on tabType.
  // For demonstration, it splits by index. Replace with your own logic.
  dynamic _filterSections(List<dynamic> tbInfo, EducationTabType type) {
    if (tbInfo.isEmpty) return [];
    // print(type);
    switch (type) {
      case EducationTabType.basic:
        return tbInfo.where((e) => e.category == 'basic').toList();
      case EducationTabType.mythFact:
        return Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 760),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(18),
                    child: Material(
                      elevation: 4,
                      color: Colors.white,
                      child: InteractiveViewer(
                        minScale: 0.8,
                        maxScale: 4.0,
                        child: Image.asset(
                          'assets/images/myth_fact.jpeg',
                          fit: BoxFit.contain,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.zoom_in_rounded,
                          size: 16, color: Colors.blueGrey),
                      SizedBox(width: 6),
                      Text(
                        'Gunakan pinch atau scroll untuk memperbesar gambar',
                        style: TextStyle(fontSize: 12, color: Colors.blueGrey),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
      case EducationTabType.faq:
        return tbInfo.where((e) => e.category == 'faq').toList();
    }
  }

  Widget _buildSection({
    required BuildContext context,
    required TbInfo section,
    required bool isAdmin,
    required String number,
    required String title,
    required Widget content,
    String? imageUrl,
    bool isImageLeft = false,
  }) {
    final cardRadius = BorderRadius.circular(24);

    Widget imageWidget = imageUrl != null
        ? ClipRRect(
            borderRadius: cardRadius,
            child: Image.network(
              imageUrl,
              width: 100,
              height: 100,
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => Container(
                width: 100,
                height: 100,
                color: Colors.grey.shade200,
                child: const Icon(Icons.broken_image, color: Colors.grey),
              ),
            ),
          )
        : const SizedBox.shrink();

    Widget sectionTextContent = Expanded(
      child: Padding(
        padding: EdgeInsets.symmetric(
            horizontal: imageUrl != null ? 8 : 16, vertical: 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                imageUrl != null
                    ? _buildNumberCircle(number)
                    : const SizedBox.shrink(),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    title,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: Colors.blueAccent,
                    ),
                  ),
                ),
                if (isAdmin) ...[
                  IconButton(
                    tooltip: 'Edit',
                    icon: const Icon(Icons.edit_outlined,
                        size: 19, color: Colors.blueAccent),
                    onPressed: () => _editSection(context, section),
                  ),
                  IconButton(
                    tooltip: 'Hapus',
                    icon: const Icon(Icons.delete_outline,
                        size: 19, color: Colors.redAccent),
                    onPressed: () => _deleteSection(context, section),
                  ),
                ],
              ],
            ),
            const SizedBox(height: 12),
            content,
          ],
        ),
      ),
    );

    return Material(
      elevation: 4,
      borderRadius: cardRadius,
      shadowColor: Colors.blueAccent.withOpacity(0.08),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: cardRadius,
          color: Colors.white,
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: isImageLeft
              ? [
                  imageWidget,
                  sectionTextContent,
                ]
              : [
                  sectionTextContent,
                  imageWidget,
                ],
        ),
      ),
    );
  }

  Widget _buildNumberCircle(String number) {
    return Container(
      width: 32,
      height: 32,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF64B5F6), Color(0xFF1976D2)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: Colors.blueAccent.withOpacity(0.15),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      alignment: Alignment.center,
      child: Text(
        number,
        style: const TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.bold,
          fontSize: 16,
        ),
      ),
    );
  }
}
