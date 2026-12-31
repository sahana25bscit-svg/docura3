import 'package:docura/core/constants.dart';
import 'package:docura/core/data/service_catalog.dart';
import 'package:docura/core/enums.dart';
import 'package:docura/models/app_settings.dart';
import 'package:docura/models/checklist_progress.dart';
import 'package:docura/models/wallet_document.dart';
import 'package:docura/utils/export_formatter.dart';
import 'package:docura/utils/formatters.dart';
import 'package:docura/utils/readiness_utils.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Models JSON serialization', () {
    test('ChecklistProgress round-trips through JSON', () {
      final now = DateTime(2026, 12, 31, 10, 30);
      final original = ChecklistProgress(
        serviceId: 'passport',
        scenarioId: 'passport_fresh_adult',
        status: ChecklistStatus.ready,
        checkedDocIds: {'pass_poa', 'pass_dob'},
        docNotes: {'pass_poa': 'Bring electricity bill'},
        createdAt: now,
        updatedAt: now,
      );

      final restored = ChecklistProgress.fromJson(original.toJson());
      expect(restored.key, 'passport::passport_fresh_adult');
      expect(restored.status, ChecklistStatus.ready);
      expect(restored.checkedDocIds, {'pass_poa', 'pass_dob'});
      expect(restored.docNotes['pass_poa'], 'Bring electricity bill');
    });

    test('WalletEntry round-trips through JSON', () {
      final now = DateTime(2026, 12, 31);
      final entry = WalletEntry(
        masterDocId: 'aadhaar',
        status: WalletDocStatus.have,
        note: 'Mobile linked',
        updatedAt: now,
      );

      final restored = WalletEntry.fromJson(entry.toJson());
      expect(restored.masterDocId, 'aadhaar');
      expect(restored.status, WalletDocStatus.have);
      expect(restored.note, 'Mobile linked');
    });

    test('AppSettings clamps textScale safely', () {
      final parsed = AppSettings.fromJson({
        'themePreference': 'dark',
        'textScale': 5.0,
        'simpleMode': false,
        'highContrast': true,
      });
      expect(parsed.themePreference, AppThemePreference.dark);
      expect(parsed.textScale, lessThanOrEqualTo(1.4));
      expect(parsed.simpleMode, isFalse);
      expect(parsed.highContrast, isTrue);

      final defaults = AppSettings.fromJson({});
      expect(defaults.textScale, AppConstants.scaleNormal);
      expect(defaults.simpleMode, isTrue);
    });
  });

  group('ReadinessUtils & ExportFormatter', () {
    test('calculates mandatory readiness and wallet matches accurately', () {
      final passport = ServiceCatalog.serviceById('passport')!;
      final fresh = passport.scenarioById('passport_fresh_adult')!;

      final partial = ReadinessUtils.calculate(
        scenario: fresh,
        checkedDocIds: {'pass_poa'},
        walletStatus: {'aadhaar': WalletDocStatus.have},
      );
      expect(partial.isReadyToApply, isFalse);
      expect(partial.missingMandatory, 1);
      expect(partial.walletMatchedCount, 1);

      final ready = ReadinessUtils.calculate(
        scenario: fresh,
        checkedDocIds: {'pass_poa', 'pass_dob'},
      );
      expect(ready.isReadyToApply, isTrue);
      expect(ready.missingMandatory, 0);
    });

    test('filters documents by requirement and completion state', () {
      final passport = ServiceCatalog.serviceById('passport')!;
      final fresh = passport.scenarioById('passport_fresh_adult')!;
      final checked = {'pass_poa'};

      final mandatory = ReadinessUtils.filterDocuments(
        items: fresh.requirements,
        checkedDocIds: checked,
        filter: ChecklistFilter.mandatory,
      );
      expect(mandatory.every((d) => d.isMandatory), isTrue);

      final ready = ReadinessUtils.filterDocuments(
        items: fresh.requirements,
        checkedDocIds: checked,
        filter: ChecklistFilter.ready,
      );
      expect(ready.length, 1);

      final missing = ReadinessUtils.filterDocuments(
        items: fresh.requirements,
        checkedDocIds: checked,
        filter: ChecklistFilter.missing,
      );
      expect(missing.length, fresh.requirements.length - 1);
    });

    test('builds plain-text summary including notes and next steps', () {
      final pan = ServiceCatalog.serviceById('pan_card')!;
      final adult = pan.scenarioById('pan_new_adult')!;
      final progress = ChecklistProgress(
        serviceId: pan.id,
        scenarioId: adult.id,
        status: ChecklistStatus.inProgress,
        checkedDocIds: {'pan_poi'},
        docNotes: {'pan_poi': 'Aadhaar PDF ready'},
        createdAt: DateTime(2026, 12, 31),
        updatedAt: DateTime(2026, 12, 31),
      );

      final text = ExportFormatter.buildChecklistText(
        service: pan,
        scenario: adult,
        progress: progress,
      );
      expect(text, contains('DOCURA — DOCUMENT CHECKLIST'));
      expect(text, contains('[x] Proof of Identity'));
      expect(text, contains('Note: Aadhaar PDF ready'));
      expect(text, contains('NEXT STEPS'));
    });

    test('formats relative dates cleanly', () {
      final now = DateTime(2026, 12, 31, 12, 0);
      expect(AppFormatters.relativeTime(now, now: now), 'Just now');
      expect(
        AppFormatters.relativeTime(now.subtract(const Duration(hours: 3)), now: now),
        '3h ago',
      );
      expect(
        AppFormatters.relativeTime(now.subtract(const Duration(days: 1)), now: now),
        'Yesterday',
      );
      expect(
        AppFormatters.shortDate(DateTime(2026, 1, 5)),
        '05 Jan 2026',
      );
    });
  });
}
