import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tbc_screening_app/core/utils/responsive.dart';
import 'package:tbc_screening_app/presentation/widgets/responsive_container.dart';

void main() {
  testWidgets('ResponsiveContainer constrains content on desktop viewport',
      (WidgetTester tester) async {
    // Arrange
    tester.view.physicalSize = const Size(1440, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    // Act
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: ResponsiveContainer(
            maxWidth: Responsive.formMaxWidth,
            child: SizedBox(
              key: Key('inner-child'),
              width: double.infinity,
              height: 100,
            ),
          ),
        ),
      ),
    );

    // Assert
    final size = tester.getSize(find.byKey(const Key('inner-child')));
    expect(size.width, lessThanOrEqualTo(Responsive.formMaxWidth));
  });

  testWidgets('ResponsiveTwoColumn stacks vertically on mobile viewport',
      (WidgetTester tester) async {
    // Arrange
    tester.view.physicalSize = const Size(375, 812);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    // Act
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: ResponsiveTwoColumn(
            children: [
              Text('Item A'),
              Text('Item B'),
            ],
          ),
        ),
      ),
    );

    // Assert
    final aOffset = tester.getTopLeft(find.text('Item A'));
    final bOffset = tester.getTopLeft(find.text('Item B'));
    expect(bOffset.dy, greaterThan(aOffset.dy));
  });
}
