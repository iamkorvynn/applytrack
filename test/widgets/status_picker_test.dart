import 'package:applytrack/models/application_status.dart';
import 'package:applytrack/widgets/status_picker.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('shows the current status', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: StatusPicker(
            value: ApplicationStatus.interview,
            onChanged: (_) {},
          ),
        ),
      ),
    );
    expect(find.text('Interview'), findsOneWidget);
    expect(find.text('Status'), findsOneWidget);
  });

  testWidgets('tapping a status pill calls onChanged', (tester) async {
    ApplicationStatus? picked;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: StatusPicker(
            value: ApplicationStatus.applied,
            onChanged: (value) => picked = value,
          ),
        ),
      ),
    );
    await tester.tap(find.text('Offer'));
    expect(picked, ApplicationStatus.offer);
  });
}
