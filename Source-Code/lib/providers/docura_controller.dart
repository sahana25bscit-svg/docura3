import 'package:material_ui/material_ui.dart';

import '../core/data/service_catalog.dart';
import '../core/enums.dart';
import '../models/app_settings.dart';
import '../models/checklist_progress.dart';
import '../models/gov_service.dart';
import '../models/service_scenario.dart';
import '../models/wallet_document.dart';
import '../services/storage_service.dart';
import '../utils/readiness_utils.dart';

class DocuraController extends ChangeNotifier {
  DocuraController({required this._storage});

  final DocuraStorage _storage;

  bool _isLoaded = false;
  bool _onboardingComplete = false;
  List<String> _recentSearches = [];
  Map<String, ChecklistProgress> _checklists = {};
  Map<String, WalletEntry> _wallet = {};
  Set<String> _bookmarks = {};
  AppSettings _settings = const AppSettings();

  bool get isLoaded => _isLoaded;
  bool get onboardingComplete => _onboardingComplete;
  List<String> get recentSearches => List.unmodifiable(_recentSearches);
  Map<String, ChecklistProgress> get checklists => Map.unmodifiable(_checklists);
  Map<String, WalletEntry> get wallet => Map.unmodifiable(_wallet);
  Set<String> get bookmarks => Set.unmodifiable(_bookmarks);
  AppSettings get settings => _settings;

  ThemeMode get themeMode => switch (_settings.themePreference) {
        AppThemePreference.system => ThemeMode.system,
        AppThemePreference.light => ThemeMode.light,
        AppThemePreference.dark => ThemeMode.dark,
      };

  List<ChecklistProgress> get sortedChecklists {
    final list = _checklists.values.toList()
      ..sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
    return list;
  }

  Map<String, WalletDocStatus> get walletStatusMap =>
      _wallet.map((k, v) => MapEntry(k, v.status));

  int get walletHaveCount =>
      _wallet.values.where((e) => e.status == WalletDocStatus.have).length;

  int get walletRenewalCount => _wallet.values
      .where((e) => e.status == WalletDocStatus.needsRenewal)
      .length;

  int get totalReadyDocuments =>
      _checklists.values.fold(0, (sum, c) => sum + c.checkedDocIds.length);

  int get readyChecklistCount => _checklists.values
      .where((c) => c.status == ChecklistStatus.ready)
      .length;

  int get inProgressChecklistCount => _checklists.values
      .where((c) => c.status == ChecklistStatus.inProgress)
      .length;

  int get submittedChecklistCount => _checklists.values
      .where((c) => c.status == ChecklistStatus.submitted)
      .length;

  Future<void> init() async {
    if (_isLoaded) return;
    try {
      _checklists = await _storage.loadChecklists();
      _wallet = await _storage.loadWallet();
      _bookmarks = await _storage.loadBookmarks();
      _settings = await _storage.loadSettings();
      _onboardingComplete = await _storage.loadOnboardingComplete();
      _recentSearches = await _storage.loadRecentSearches();
    } catch (e) {
      debugPrint('Docura storage load fallback: $e');
    } finally {
      _isLoaded = true;
      notifyListeners();
    }
  }

  Future<void> _persistSafely(Future<void> Function() task) async {
    try {
      await task();
    } catch (e) {
      debugPrint('Docura storage save skipped: $e');
    }
  }

  Future<void> completeOnboarding() async {
    if (_onboardingComplete) return;
    _onboardingComplete = true;
    notifyListeners();
    await _persistSafely(() => _storage.saveOnboardingComplete(true));
  }

  Future<void> addRecentSearch(String rawQuery) async {
    final query = rawQuery.trim();
    if (query.length < 2) return;
    final next = [
      query,
      ..._recentSearches.where((q) => q.toLowerCase() != query.toLowerCase()),
    ].take(8).toList();
    _recentSearches = next;
    notifyListeners();
    await _persistSafely(() => _storage.saveRecentSearches(_recentSearches));
  }

  Future<void> removeRecentSearch(String query) async {
    final next = _recentSearches.where((q) => q != query).toList();
    if (next.length == _recentSearches.length) return;
    _recentSearches = next;
    notifyListeners();
    await _persistSafely(() => _storage.saveRecentSearches(_recentSearches));
  }

  Future<void> clearRecentSearches() async {
    if (_recentSearches.isEmpty) return;
    _recentSearches = [];
    notifyListeners();
    await _persistSafely(() => _storage.saveRecentSearches(const []));
  }

  ChecklistProgress? getChecklist(String serviceId, String scenarioId) {
    return _checklists[ChecklistProgress.makeKey(serviceId, scenarioId)];
  }

  bool isBookmarked(String serviceId) => _bookmarks.contains(serviceId);

  WalletDocStatus walletStatusOf(String? masterDocId) {
    if (masterDocId == null) return WalletDocStatus.missing;
    return _wallet[masterDocId]?.status ?? WalletDocStatus.missing;
  }

  String walletNoteOf(String masterDocId) => _wallet[masterDocId]?.note ?? '';

  Future<void> toggleBookmark(String serviceId) async {
    final updated = Set<String>.from(_bookmarks);
    if (!updated.remove(serviceId)) {
      updated.add(serviceId);
    }
    _bookmarks = updated;
    notifyListeners();
    await _storage.saveBookmarks(_bookmarks);
  }

  Future<ChecklistProgress> startOrGetChecklist({
    required GovService service,
    required ServiceScenario scenario,
    bool syncFromWallet = true,
  }) async {
    final key = ChecklistProgress.makeKey(service.id, scenario.id);
    final existing = _checklists[key];
    if (existing != null) return existing;

    final prechecked = <String>{};
    if (syncFromWallet) {
      for (final doc in scenario.requirements) {
        if (doc.masterDocId != null &&
            walletStatusOf(doc.masterDocId) == WalletDocStatus.have) {
          prechecked.add(doc.id);
        }
      }
    }

    final now = DateTime.now();
    var created = ChecklistProgress(
      serviceId: service.id,
      scenarioId: scenario.id,
      status: ChecklistStatus.inProgress,
      checkedDocIds: prechecked,
      docNotes: const {},
      createdAt: now,
      updatedAt: now,
    );
    created = created.copyWith(
      status: ReadinessUtils.deriveStatus(
        progress: created,
        scenario: scenario,
      ),
    );

    _checklists = {..._checklists, key: created};
    notifyListeners();
    await _storage.saveChecklists(_checklists);
    return created;
  }

  Future<void> toggleDocumentChecked({
    required GovService service,
    required ServiceScenario scenario,
    required String docId,
  }) async {
    final current = await startOrGetChecklist(
      service: service,
      scenario: scenario,
      syncFromWallet: false,
    );
    final nextChecked = Set<String>.from(current.checkedDocIds);
    if (!nextChecked.remove(docId)) {
      nextChecked.add(docId);
    }
    var updated = current.copyWith(
      checkedDocIds: nextChecked,
      updatedAt: DateTime.now(),
    );
    if (updated.status != ChecklistStatus.submitted) {
      updated = updated.copyWith(
        status: ReadinessUtils.deriveStatus(
          progress: updated,
          scenario: scenario,
        ),
      );
    }
    _checklists = {..._checklists, updated.key: updated};
    notifyListeners();
    await _storage.saveChecklists(_checklists);
  }

  Future<int> syncChecklistWithWallet({
    required GovService service,
    required ServiceScenario scenario,
  }) async {
    final current = await startOrGetChecklist(
      service: service,
      scenario: scenario,
      syncFromWallet: false,
    );
    final nextChecked = Set<String>.from(current.checkedDocIds);
    var added = 0;
    for (final doc in scenario.requirements) {
      if (doc.masterDocId != null &&
          walletStatusOf(doc.masterDocId) == WalletDocStatus.have &&
          nextChecked.add(doc.id)) {
        added++;
      }
    }
    if (added == 0) return 0;

    var updated = current.copyWith(
      checkedDocIds: nextChecked,
      updatedAt: DateTime.now(),
    );
    if (updated.status != ChecklistStatus.submitted) {
      updated = updated.copyWith(
        status: ReadinessUtils.deriveStatus(
          progress: updated,
          scenario: scenario,
        ),
      );
    }
    _checklists = {..._checklists, updated.key: updated};
    notifyListeners();
    await _storage.saveChecklists(_checklists);
    return added;
  }

  Future<void> saveChecklistNote({
    required GovService service,
    required ServiceScenario scenario,
    required String note,
  }) async {
    final current = await startOrGetChecklist(
      service: service,
      scenario: scenario,
      syncFromWallet: false,
    );
    final updated = current.copyWith(
      preparationNote: note.trim(),
      updatedAt: DateTime.now(),
    );
    _checklists = {..._checklists, updated.key: updated};
    notifyListeners();
    await _storage.saveChecklists(_checklists);
  }

  Future<void> saveDocumentNote({
    required GovService service,
    required ServiceScenario scenario,
    required String docId,
    required String note,
  }) async {
    final current = await startOrGetChecklist(
      service: service,
      scenario: scenario,
      syncFromWallet: false,
    );
    final nextNotes = Map<String, String>.from(current.docNotes);
    final trimmed = note.trim();
    if (trimmed.isEmpty) {
      nextNotes.remove(docId);
    } else {
      nextNotes[docId] = trimmed;
    }
    final updated = current.copyWith(
      docNotes: nextNotes,
      updatedAt: DateTime.now(),
    );
    _checklists = {..._checklists, updated.key: updated};
    notifyListeners();
    await _storage.saveChecklists(_checklists);
  }

  Future<void> setChecklistStatus({
    required GovService service,
    required ServiceScenario scenario,
    required ChecklistStatus status,
  }) async {
    final current = await startOrGetChecklist(
      service: service,
      scenario: scenario,
      syncFromWallet: false,
    );
    final nextStatus = status == ChecklistStatus.submitted
        ? ChecklistStatus.submitted
        : ReadinessUtils.deriveStatus(
            progress: current.copyWith(status: status),
            scenario: scenario,
          );
    final updated = current.copyWith(
      status: nextStatus,
      updatedAt: DateTime.now(),
    );
    _checklists = {..._checklists, updated.key: updated};
    notifyListeners();
    await _storage.saveChecklists(_checklists);
  }

  Future<void> resetChecklist({
    required GovService service,
    required ServiceScenario scenario,
  }) async {
    final key = ChecklistProgress.makeKey(service.id, scenario.id);
    final existing = _checklists[key];
    if (existing == null) return;
    final updated = existing.copyWith(
      status: ChecklistStatus.inProgress,
      checkedDocIds: const {},
      docNotes: const {},
      updatedAt: DateTime.now(),
    );
    _checklists = {..._checklists, key: updated};
    notifyListeners();
    await _storage.saveChecklists(_checklists);
  }

  Future<void> renameChecklist({
    required String serviceId,
    required String scenarioId,
    required String customTitle,
  }) async {
    final key = ChecklistProgress.makeKey(serviceId, scenarioId);
    final existing = _checklists[key];
    if (existing == null) return;
    final trimmed = customTitle.trim();
    final updated = trimmed.isEmpty
        ? existing.copyWith(clearCustomTitle: true, updatedAt: DateTime.now())
        : existing.copyWith(customTitle: trimmed, updatedAt: DateTime.now());
    _checklists = {..._checklists, key: updated};
    notifyListeners();
    await _storage.saveChecklists(_checklists);
  }

  Future<void> deleteChecklist(String serviceId, String scenarioId) async {
    final key = ChecklistProgress.makeKey(serviceId, scenarioId);
    if (!_checklists.containsKey(key)) return;
    final next = Map<String, ChecklistProgress>.from(_checklists)..remove(key);
    _checklists = next;
    notifyListeners();
    await _storage.saveChecklists(_checklists);
  }

  ChecklistStatus effectiveStatusFor(ChecklistProgress progress) {
    final resolved = ServiceCatalog.resolveTarget(
      progress.serviceId,
      progress.scenarioId,
    );
    if (resolved == null) return progress.status;
    return ReadinessUtils.deriveStatus(
      progress: progress,
      scenario: resolved.scenario,
    );
  }

  Future<void> setWalletStatus(
    String masterDocId,
    WalletDocStatus status, {
    String? note,
  }) async {
    final current = _wallet[masterDocId];
    final updated = WalletEntry(
      masterDocId: masterDocId,
      status: status,
      note: note ?? current?.note ?? '',
      updatedAt: DateTime.now(),
    );
    _wallet = {..._wallet, masterDocId: updated};
    notifyListeners();
    await _storage.saveWallet(_wallet);
  }

  Future<void> updateSettings(AppSettings settings) async {
    _settings = settings;
    notifyListeners();
    await _storage.saveSettings(_settings);
  }

  Future<void> clearAllData() async {
    _checklists = {};
    _wallet = {};
    _bookmarks = {};
    _recentSearches = [];
    _onboardingComplete = false;
    _settings = const AppSettings();
    notifyListeners();
    await _storage.clearAll();
  }

  ReadinessSummary summaryFor(ChecklistProgress progress) {
    final resolved = ServiceCatalog.resolveTarget(
      progress.serviceId,
      progress.scenarioId,
    );
    if (resolved == null) {
      return const ReadinessSummary(
        totalCount: 0,
        checkedCount: 0,
        mandatoryTotal: 0,
        mandatoryChecked: 0,
        walletMatchedCount: 0,
      );
    }
    return ReadinessUtils.calculate(
      scenario: resolved.scenario,
      checkedDocIds: progress.checkedDocIds,
      walletStatus: walletStatusMap,
    );
  }
}
