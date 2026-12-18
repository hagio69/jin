import 'dart:convert';
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:photo_manager/photo_manager.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../services/notification_service.dart';

/// 사용자가 만든 앨범 (사진 원본은 그대로 두고 ID만 휴대폰에 저장)
class UserAlbum {
  final String id;
  String name;
  final List<String> assetIds;
  final int colorIndex;

  UserAlbum({
    required this.id,
    required this.name,
    List<String>? assetIds,
    this.colorIndex = 0,
  }) : assetIds = assetIds ?? <String>[];

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'assetIds': assetIds,
        'colorIndex': colorIndex,
      };

  factory UserAlbum.fromJson(Map<String, dynamic> j) => UserAlbum(
        id: j['id'] as String,
        name: j['name'] as String,
        assetIds: (j['assetIds'] as List).map((e) => e.toString()).toList(),
        colorIndex: (j['colorIndex'] as num?)?.toInt() ?? 0,
      );
}

class MonthGroup {
  final int year;
  final int month;
  final List<AssetEntity> assets;
  MonthGroup(this.year, this.month, this.assets);
  String get label => '$year년 $month월';
}

enum LoadStatus { starting, needPermission, ready }

enum _CleanAction { keep, trash }

class AppState extends ChangeNotifier {
  static const _kFavorites = 'favorites';
  static const _kAlbums = 'albums';
  static const _kTrash = 'trash_ids';
  static const _kKept = 'kept_ids';
  static const _kDailyOn = 'daily_on';
  static const _kDailyHour = 'daily_hour';
  static const _kDailyMinute = 'daily_minute';
  static const _kWeeklyOn = 'weekly_on';

  SharedPreferences? _prefs;

  LoadStatus status = LoadStatus.starting;
  bool isLoading = false;
  bool limitedAccess = false;

  List<AssetEntity> _assets = [];
  final Map<String, AssetEntity> _byId = {};
  int _totalOnDevice = 0;

  Set<String> favorites = {};
  List<UserAlbum> albums = [];
  Set<String> trashIds = {};
  Set<String> keptIds = {};
  final List<(String, _CleanAction)> _undoStack = [];

  bool dailyMemoryOn = false;
  int dailyHour = 9;
  int dailyMinute = 0;
  bool weeklyCleanOn = false;

  List<MonthGroup>? _groupCache;

  List<AssetEntity> get assets => _assets;
  AssetEntity? byId(String id) => _byId[id];
  bool get canUndo => _undoStack.isNotEmpty;

  static PermissionRequestOption get _permOption => PermissionRequestOption(
        androidPermission: AndroidPermission(
          type: RequestType.image,
          mediaLocation: false,
        ),
      );

  // ───────────────────────── 초기화 / 저장 ─────────────────────────

  Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
    _loadPrefs();
    notifyListeners();
    await _restoreSchedules();
    await requestPermissionAndLoad();
  }

  void _loadPrefs() {
    final p = _prefs!;
    favorites = (p.getStringList(_kFavorites) ?? []).toSet();
    trashIds = (p.getStringList(_kTrash) ?? []).toSet();
    keptIds = (p.getStringList(_kKept) ?? []).toSet();
    final raw = p.getString(_kAlbums);
    if (raw != null && raw.isNotEmpty) {
      try {
        albums = (jsonDecode(raw) as List)
            .map((e) => UserAlbum.fromJson(Map<String, dynamic>.from(e as Map)))
            .toList();
      } catch (_) {
        albums = [];
      }
    }
    dailyMemoryOn = p.getBool(_kDailyOn) ?? false;
    dailyHour = p.getInt(_kDailyHour) ?? 9;
    dailyMinute = p.getInt(_kDailyMinute) ?? 0;
    weeklyCleanOn = p.getBool(_kWeeklyOn) ?? false;
  }

  Future<void> _save() async {
    final p = _prefs;
    if (p == null) return;
    await p.setStringList(_kFavorites, favorites.toList());
    await p.setStringList(_kTrash, trashIds.toList());
    await p.setStringList(_kKept, keptIds.toList());
    await p.setString(
        _kAlbums, jsonEncode(albums.map((a) => a.toJson()).toList()));
    await p.setBool(_kDailyOn, dailyMemoryOn);
    await p.setInt(_kDailyHour, dailyHour);
    await p.setInt(_kDailyMinute, dailyMinute);
    await p.setBool(_kWeeklyOn, weeklyCleanOn);
  }

  Future<void> _restoreSchedules() async {
    try {
      if (dailyMemoryOn) {
        await NotificationService.scheduleDailyMemory(dailyHour, dailyMinute);
      }
      if (weeklyCleanOn) await NotificationService.scheduleWeeklyCleanup();
    } catch (e) {
      debugPrint('알림 예약 복원 실패: $e');
    }
  }

  // ───────────────────────── 권한 / 사진 불러오기 ─────────────────────────

  Future<void> requestPermissionAndLoad() async {
    final ps = await PhotoManager.requestPermissionExtend(
        requestOption: _permOption);
    await _applyPermission(ps);
  }

  /// 앱으로 돌아왔을 때 (팝업 없이) 상태만 확인
  Future<void> onResume() async {
    if (status == LoadStatus.starting) return;
    final ps = await PhotoManager.getPermissionState(requestOption: _permOption);
    if (!ps.hasAccess) {
      status = LoadStatus.needPermission;
      notifyListeners();
      return;
    }
    if (status == LoadStatus.needPermission) {
      await _applyPermission(ps);
    } else {
      limitedAccess = ps == PermissionState.limited;
      await refreshIfChanged();
    }
  }

  Future<void> _applyPermission(PermissionState ps) async {
    if (!ps.hasAccess) {
      status = LoadStatus.needPermission;
      notifyListeners();
      return;
    }
    limitedAccess = ps == PermissionState.limited;
    status = LoadStatus.ready;
    notifyListeners();
    await loadAssets();
  }

  Future<AssetPathEntity?> _allPath() async {
    final paths = await PhotoManager.getAssetPathList(
      onlyAll: true,
      type: RequestType.image,
      filterOption: FilterOptionGroup(
        orders: [const OrderOption(type: OrderOptionType.createDate, asc: false)],
      ),
    );
    return paths.isEmpty ? null : paths.first;
  }

  Future<void> loadAssets() async {
    if (isLoading) return;
    isLoading = true;
    notifyListeners();
    try {
      final path = await _allPath();
      final loaded = <AssetEntity>[];
      if (path != null) {
        final count = await path.assetCountAsync;
        _totalOnDevice = count;
        const pageSize = 400;
        for (var start = 0; start < count; start += pageSize) {
          final page = await path.getAssetListRange(
            start: start,
            end: min(start + pageSize, count),
          );
          loaded.addAll(page);
          if (start == 0) _publish(List.of(loaded)); // 첫 페이지 즉시 표시
        }
      } else {
        _totalOnDevice = 0;
      }
      _publish(loaded);
      _cleanupMissingIds();
    } catch (e) {
      debugPrint('사진 불러오기 실패: $e');
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  void _publish(List<AssetEntity> list) {
    _assets = list;
    _byId
      ..clear()
      ..addEntries(list.map((a) => MapEntry(a.id, a)));
    _groupCache = null;
    notifyListeners();
  }

  Future<void> refreshIfChanged() async {
    try {
      final path = await _allPath();
      final count = path == null ? 0 : await path.assetCountAsync;
      if (count != _totalOnDevice) await loadAssets();
    } catch (_) {}
  }

  /// 갤러리에서 사라진 사진 ID 정리
  void _cleanupMissingIds() {
    if (_assets.isEmpty) return;
    bool exists(String id) => _byId.containsKey(id);
    favorites.removeWhere((id) => !exists(id));
    trashIds.removeWhere((id) => !exists(id));
    keptIds.removeWhere((id) => !exists(id));
    for (final a in albums) {
      a.assetIds.removeWhere((id) => !exists(id));
    }
    _save();
  }

  // ───────────────────────── 타임라인 / 오늘의 추억 ─────────────────────────

  List<MonthGroup> get monthGroups {
    final cached = _groupCache;
    if (cached != null) return cached;
    final groups = <MonthGroup>[];
    for (final a in _assets) {
      final d = a.createDateTime;
      if (groups.isEmpty ||
          groups.last.year != d.year ||
          groups.last.month != d.month) {
        groups.add(MonthGroup(d.year, d.month, []));
      }
      groups.last.assets.add(a);
    }
    _groupCache = groups;
    return groups;
  }

  /// 몇 년 전 오늘 찍은 사진
  List<AssetEntity> get todayMemories {
    final now = DateTime.now();
    return _assets.where((a) {
      final d = a.createDateTime;
      return d.month == now.month && d.day == now.day && d.year < now.year;
    }).toList();
  }

  // ───────────────────────── 촬영 ─────────────────────────

  Future<bool> saveCapturedPhoto(String filePath) async {
    try {
      final title = 'memory_${DateTime.now().millisecondsSinceEpoch}.jpg';
      final AssetEntity? saved =
          await PhotoManager.editor.saveImageWithPath(filePath, title: title);
      if (saved == null) return false;
      _assets = [saved, ..._assets];
      _byId[saved.id] = saved;
      _totalOnDevice++;
      _groupCache = null;
      notifyListeners();
      return true;
    } catch (e) {
      debugPrint('사진 저장 실패: $e');
      return false;
    }
  }

  // ───────────────────────── 즐겨찾기 ─────────────────────────

  bool isFavorite(String id) => favorites.contains(id);

  void toggleFavorite(String id) {
    if (!favorites.remove(id)) favorites.add(id);
    notifyListeners();
    _save();
  }

  List<AssetEntity> get favoriteAssets =>
      _assets.where((a) => favorites.contains(a.id)).toList();

  // ───────────────────────── 앨범 ─────────────────────────

  UserAlbum? albumById(String id) {
    for (final a in albums) {
      if (a.id == id) return a;
    }
    return null;
  }

  List<AssetEntity> assetsOf(UserAlbum album) => album.assetIds
      .map((id) => _byId[id])
      .whereType<AssetEntity>()
      .toList();

  UserAlbum createAlbum(String name) {
    final album = UserAlbum(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      name: name.trim().isEmpty ? '새 앨범' : name.trim(),
      colorIndex: albums.length % 6,
    );
    albums = [...albums, album];
    notifyListeners();
    _save();
    return album;
  }

  void renameAlbum(String albumId, String name) {
    final a = albumById(albumId);
    if (a == null || name.trim().isEmpty) return;
    a.name = name.trim();
    notifyListeners();
    _save();
  }

  void deleteAlbum(String albumId) {
    albums = albums.where((a) => a.id != albumId).toList();
    notifyListeners();
    _save();
  }

  int addToAlbum(String albumId, Iterable<String> ids) {
    final a = albumById(albumId);
    if (a == null) return 0;
    var added = 0;
    for (final id in ids) {
      if (!a.assetIds.contains(id)) {
        a.assetIds.insert(0, id);
        added++;
      }
    }
    notifyListeners();
    _save();
    return added;
  }

  void removeFromAlbum(String albumId, Iterable<String> ids) {
    final a = albumById(albumId);
    if (a == null) return;
    final set = ids.toSet();
    a.assetIds.removeWhere(set.contains);
    notifyListeners();
    _save();
  }

  // ───────────────────────── 정리 (스와이프) ─────────────────────────

  List<AssetEntity> cleanupQueue({required bool oldestFirst}) {
    final list = _assets
        .where((a) => !keptIds.contains(a.id) && !trashIds.contains(a.id))
        .toList();
    return oldestFirst ? list.reversed.toList() : list;
  }

  void markKeep(String id) {
    keptIds.add(id);
    _undoStack.add((id, _CleanAction.keep));
    notifyListeners();
    _save();
  }

  void markTrash(String id) {
    trashIds.add(id);
    _undoStack.add((id, _CleanAction.trash));
    notifyListeners();
    _save();
  }

  void undoLast() {
    if (_undoStack.isEmpty) return;
    final (id, action) = _undoStack.removeLast();
    if (action == _CleanAction.keep) {
      keptIds.remove(id);
    } else {
      trashIds.remove(id);
    }
    notifyListeners();
    _save();
  }

  void restoreFromTrash(String id) {
    trashIds.remove(id);
    notifyListeners();
    _save();
  }

  List<AssetEntity> get trashAssets =>
      _assets.where((a) => trashIds.contains(a.id)).toList();

  void resetCleanupProgress() {
    keptIds.clear();
    _undoStack.clear();
    notifyListeners();
    _save();
  }

  // ───────────────────────── 삭제 ─────────────────────────

  /// 실제 기기에서 삭제 (Android 11+ 는 시스템 확인 창이 뜹니다)
  Future<int> deleteAssets(List<String> ids) async {
    if (ids.isEmpty) return 0;
    try {
      final deleted = await PhotoManager.editor.deleteWithIds(ids);
      if (deleted.isEmpty) return 0;
      final set = deleted.toSet();
      _assets = _assets.where((a) => !set.contains(a.id)).toList();
      for (final id in set) {
        _byId.remove(id);
      }
      _totalOnDevice = max(0, _totalOnDevice - set.length);
      favorites.removeAll(set);
      trashIds.removeAll(set);
      keptIds.removeAll(set);
      _undoStack.removeWhere((e) => set.contains(e.$1));
      for (final a in albums) {
        a.assetIds.removeWhere(set.contains);
      }
      _groupCache = null;
      notifyListeners();
      _save();
      return set.length;
    } catch (e) {
      debugPrint('삭제 실패: $e');
      return 0;
    }
  }

  Future<int> emptyTrash() => deleteAssets(trashIds.toList());

  // ───────────────────────── 알림 설정 ─────────────────────────

  Future<bool> setDailyMemory(bool on) async {
    if (on) {
      final ok = await NotificationService.requestPermission();
      if (!ok) return false;
      await NotificationService.scheduleDailyMemory(dailyHour, dailyMinute);
    } else {
      await NotificationService.cancelDailyMemory();
    }
    dailyMemoryOn = on;
    notifyListeners();
    await _save();
    return true;
  }

  Future<void> setDailyTime(int hour, int minute) async {
    dailyHour = hour;
    dailyMinute = minute;
    if (dailyMemoryOn) {
      await NotificationService.scheduleDailyMemory(hour, minute);
    }
    notifyListeners();
    await _save();
  }

  Future<bool> setWeeklyClean(bool on) async {
    if (on) {
      final ok = await NotificationService.requestPermission();
      if (!ok) return false;
      await NotificationService.scheduleWeeklyCleanup();
    } else {
      await NotificationService.cancelWeeklyCleanup();
    }
    weeklyCleanOn = on;
    notifyListeners();
    await _save();
    return true;
  }
}
