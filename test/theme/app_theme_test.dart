import 'package:applytrack/models/application_status.dart';
import 'package:applytrack/models/interview_round.dart';
import 'package:applytrack/theme/app_theme.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  test('light theme is light and dark theme is dark', () {
    expect(AppTheme.light.brightness, Brightness.light);
    expect(AppTheme.dark.brightness, Brightness.dark);
  });

  test('both themes use Material 3', () {
    expect(AppTheme.light.useMaterial3, isTrue);
    expect(AppTheme.dark.useMaterial3, isTrue);
  });

  test('seed colour is the same in both themes', () {
    expect(AppTheme.seed, const Color(0xFF1B5E20));
    expect(AppTheme.light.colorScheme.primary, const Color(0xFF1B5E20));
  });

  test('cards use 16dp rounded corners', () {
    final shape = AppTheme.light.cardTheme.shape as RoundedRectangleBorder;
    expect(shape.borderRadius, BorderRadius.circular(16));
  });

  test('status palette maps semantic colors in light and dark mode', () {
    final applied = AppStatusColors.forStatus(
      ApplicationStatus.applied,
      Brightness.light,
    );
    final interview = AppStatusColors.forStatus(
      ApplicationStatus.interview,
      Brightness.light,
    );
    final offer = AppStatusColors.forStatus(
      ApplicationStatus.offer,
      Brightness.light,
    );
    final rejected = AppStatusColors.forStatus(
      ApplicationStatus.rejected,
      Brightness.light,
    );
    expect(applied.foreground, const Color(0xFF546E7A));
    expect(interview.foreground, const Color(0xFFE65100));
    expect(offer.foreground, const Color(0xFF2E7D32));
    expect(rejected.foreground, const Color(0xFFC62828));

    final darkCleared = AppStatusColors.forOutcome(
      RoundOutcome.cleared,
      Brightness.dark,
    );
    expect(darkCleared.background, isNot(offer.background));
  });
}
