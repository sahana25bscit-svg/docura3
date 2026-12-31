import 'package:docura/core/data/service_catalog.dart';
import 'package:docura/core/enums.dart';
import 'package:docura/models/app_settings.dart';
import 'package:docura/models/checklist_progress.dart';
import 'package:docura/models/wallet_document.dart';
import 'package:docura/providers/docura_controller.dart';
import 'package:docura/services/storage_service.dart';
import 'package:flutter_test/flutter_test.dart';

class InMemoryDocuraStorage implements DocuraStorage {
  Map<String, ChecklistProgress> checklists = {};
  Map<String, WalletEntry> wallet = {};
  Set<String> bookmarks = {};
  AppSettings settings = const AppSettings();
  bool onboardingComplete = true;
  List<String> recentSearches = [];

  @override
  Future<void> clearAll() async {
    checklists = {};
    wallet = {};
    bookmarks = {};
    recentSearches = [];
    onboardingComplete = false;
    settings = const AppSettings();
  }

  @override
  Future<Set<String>> loadBookmarks() async => Set.from(bookmarks);

  @override
  Future<Map<String, ChecklistProgress>> loadChecklists() async =>
      Map.from(checklists);

  @override
  Future<AppSettings> loadSettings() async => settings;

  @override
  Future<Map<String, WalletEntry>> loadWallet() async => Map.from(wallet);

  @override
  Future<void> saveBookmarks(Set<String> serviceIds) async {
    bookmarks = Set.from(serviceIds);
  }

  @override
  Future<void> saveChecklists(Map<String, ChecklistProgress> data) async {
    checklists = Map.from(data);
  }

  @override
  Future<void> saveSettings(AppSettings s) async {
    settings = s;
  }

  @override
  Future<void> saveWallet(Map<String, WalletEntry> data) async {
    wallet = Map.from(data);
  }

  @override
  Future<bool> loadOnboardingComplete() async => onboardingComplete;

  @override
  Future<void> saveOnboardingComplete(bool completed) async {
    onboardingComplete = completed;
  }

  @override
  Future<List<String>> loadRecentSearches() async => List.from(recentSearches);

  @override
  Future<void> saveRecentSearches(List<String> queries) async {
    recentSearches = List.from(queries);
  }
}

void main() {
  test('controller persists wallet auto-sync, notes, bookmarks, and reset', () async {
    final storage = InMemoryDocuraStorage();
    final controller = DocuraController(storage: storage);
    await controller.init();

    // Mark Aadhaar ready in Wallet
    await controller.setWalletStatus('aadhaar', WalletDocStatus.have);
    expect(controller.walletHaveCount, 1);

    // Start Passport Fresh Adult — Aadhaar-linked PoA should be pre-checked
    final passport = ServiceCatalog.serviceById('passport')!;
    final fresh = passport.scenarioById('passport_fresh_adult')!;
    final started = await controller.startOrGetChecklist(
      service: passport,
      scenario: fresh,
    );
    expect(started.checkedDocIds, contains('pass_poa'));
    expect(started.status, ChecklistStatus.inProgress);

    // Toggle remaining mandatory doc -> becomes Ready
    await controller.toggleDocumentChecked(
      service: passport,
      scenario: fresh,
      docId: 'pass_dob',
    );
    expect(
      controller.getChecklist(passport.id, fresh.id)!.status,
      ChecklistStatus.ready,
    );

    // Save note
    await controller.saveDocumentNote(
      service: passport,
      scenario: fresh,
      docId: 'pass_dob',
      note: 'Original in blue folder',
    );
    expect(
      controller.getChecklist(passport.id, fresh.id)!.docNotes['pass_dob'],
      'Original in blue folder',
    );

    // Mark submitted & toggle bookmark
    await controller.setChecklistStatus(
      service: passport,
      scenario: fresh,
      status: ChecklistStatus.submitted,
    );
    expect(controller.submittedChecklistCount, 1);

    await controller.toggleBookmark(passport.id);
    expect(controller.isBookmarked(passport.id), isTrue);

    // Clear all data
    await controller.clearAllData();
    expect(controller.checklists, isEmpty);
    expect(controller.walletHaveCount, 0);
    expect(controller.bookmarks, isEmpty);
  });
}
