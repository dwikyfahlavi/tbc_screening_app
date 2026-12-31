import 'package:flutter/material.dart';
import 'package:tbc_screening_app/core/utils/responsive.dart';

/// Centers [child] horizontally and caps its width at [maxWidth].
class ResponsiveContainer extends StatelessWidget {
  final Widget child;
  final double maxWidth;
  final EdgeInsetsGeometry? padding;
  final AlignmentGeometry alignment;

  const ResponsiveContainer({
    super.key,
    required this.child,
    this.maxWidth = Responsive.dashboardMaxWidth,
    this.padding,
    this.alignment = Alignment.topCenter,
  });

  @override
  Widget build(BuildContext context) {
    final Widget constrained = ConstrainedBox(
      constraints: BoxConstraints(maxWidth: maxWidth),
      child: child,
    );
    return Align(
      alignment: alignment,
      child: padding != null
          ? Padding(padding: padding!, child: constrained)
          : constrained,
    );
  }
}

/// A [Dialog] constrained to [maxWidth] so it never stretches across desktop screens.
class ResponsiveDialog extends StatelessWidget {
  final Widget child;
  final double maxWidth;
  final BorderRadius borderRadius;
  final Color? backgroundColor;

  const ResponsiveDialog({
    super.key,
    required this.child,
    this.maxWidth = Responsive.dialogMaxWidth,
    this.borderRadius = const BorderRadius.all(Radius.circular(16)),
    this.backgroundColor,
  });

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: backgroundColor,
      shape: RoundedRectangleBorder(borderRadius: borderRadius),
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth),
        child: child,
      ),
    );
  }
}

/// Pairs [children] into 2-column rows on tablet/desktop, or stacks vertically on mobile.
class ResponsiveTwoColumn extends StatelessWidget {
  final List<Widget> children;
  final double spacing;
  final double runSpacing;
  final bool forceSingleColumn;
  final CrossAxisAlignment rowCrossAxisAlignment;

  const ResponsiveTwoColumn({
    super.key,
    required this.children,
    this.spacing = 16,
    this.runSpacing = 0,
    this.forceSingleColumn = false,
    this.rowCrossAxisAlignment = CrossAxisAlignment.start,
  });

  @override
  Widget build(BuildContext context) {
    final useTwoColumns = !forceSingleColumn && context.isTabletOrDesktop;
    if (!useTwoColumns) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (int i = 0; i < children.length; i++) ...[
            children[i],
            if (runSpacing > 0 && i < children.length - 1)
              SizedBox(height: runSpacing),
          ],
        ],
      );
    }

    final rows = <Widget>[];
    for (int i = 0; i < children.length; i += 2) {
      final hasRight = i + 1 < children.length;
      rows.add(
        Row(
          crossAxisAlignment: rowCrossAxisAlignment,
          children: [
            Expanded(child: children[i]),
            SizedBox(width: spacing),
            Expanded(child: hasRight ? children[i + 1] : const SizedBox.shrink()),
          ],
        ),
      );
      if (runSpacing > 0 && i + 2 < children.length) {
        rows.add(SizedBox(height: runSpacing));
      }
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: rows,
    );
  }
}

/// Responsive auth shell: split-screen hero on desktop, centered card on mobile/tablet.
class ResponsiveAuthShell extends StatelessWidget {
  final Widget formCard;
  final String heroTitle;
  final String heroSubtitle;

  const ResponsiveAuthShell({
    super.key,
    required this.formCard,
    this.heroTitle = 'TBC Screening App',
    this.heroSubtitle =
        'Sistem skrining, pemantauan target, dan edukasi Tuberkulosis terintegrasi.',
  });

  @override
  Widget build(BuildContext context) {
    final formArea = Center(
      child: SingleChildScrollView(
        padding: EdgeInsets.symmetric(
          horizontal: context.isMobile ? 20 : 32,
          vertical: 28,
        ),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: Responsive.authMaxWidth),
          child: formCard,
        ),
      ),
    );

    if (!context.isDesktop) {
      return formArea;
    }

    return Row(
      children: [
        Expanded(
          flex: 5,
          child: Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xFF2F6BFF), Color(0xFF00C2CB)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 56, vertical: 48),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 440),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.18),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: const Icon(
                        Icons.medical_services_rounded,
                        size: 48,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 28),
                    Text(
                      heroTitle,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 34,
                        fontWeight: FontWeight.bold,
                        letterSpacing: -0.5,
                        height: 1.15,
                      ),
                    ),
                    const SizedBox(height: 14),
                    Text(
                      heroSubtitle,
                      style: TextStyle(
                        color: Colors.white.withOpacity(0.92),
                        fontSize: 16,
                        height: 1.5,
                      ),
                    ),
                    const SizedBox(height: 36),
                    const _HeroFeatureRow(
                      icon: Icons.analytics_outlined,
                      text: 'Dashboard analitik & target Puskesmas/Desa real-time',
                    ),
                    const SizedBox(height: 16),
                    const _HeroFeatureRow(
                      icon: Icons.assignment_turned_in_outlined,
                      text: 'Skrining dewasa & skoring TB anak otomatis',
                    ),
                    const SizedBox(height: 16),
                    const _HeroFeatureRow(
                      icon: Icons.download_rounded,
                      text: 'Ekspor laporan Excel & CSV lintas perangkat',
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
        Expanded(
          flex: 6,
          child: formArea,
        ),
      ],
    );
  }
}

class _HeroFeatureRow extends StatelessWidget {
  final IconData icon;
  final String text;

  const _HeroFeatureRow({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.18),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, color: Colors.white, size: 20),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Text(
            text,
            style: TextStyle(
              color: Colors.white.withOpacity(0.95),
              fontSize: 14,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      ],
    );
  }
}
