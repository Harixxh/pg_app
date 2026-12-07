import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../models/pg_model.dart';
import '../services/api_service.dart';
import '../services/widget_service.dart';

class PgProvider extends ChangeNotifier {
  List<PgModel> _nearbyPgs = [];
  List<PgModel> _allPgs = [];
  List<PgModel> _favourites = [];
  final Set<String> _compareIds = {};
  PgModel? _pgOfTheWeek;
  PgModel? _ownerPg;
  int _ownerFavouriteCount = 0;

  bool _loadingNearby = false;
  bool _loadingAll = false;
  bool _loadingFavs = false;
  bool _loadingOwner = false;
  String? _nearbyError;
  String? _allError;
  String? _favError;
  String? _ownerError;

  List<PgModel> get nearbyPgs => _nearbyPgs;
  List<PgModel> get allPgs => _allPgs;
  List<PgModel> get favourites => _favourites;
  Set<String> get compareIds => _compareIds;
  PgModel? get pgOfTheWeek => _pgOfTheWeek;
  PgModel? get ownerPg => _ownerPg;
  int get ownerFavouriteCount => _ownerFavouriteCount;

  bool get isLoadingNearby => _loadingNearby;
  bool get isLoadingAll => _loadingAll;
  bool get isLoadingFavs => _loadingFavs;
  bool get isLoadingOwner => _loadingOwner;
  String? get nearbyError => _nearbyError;
  String? get allError => _allError;
  String? get favError => _favError;
  String? get ownerError => _ownerError;

  bool isFavourite(String pgId) => _favourites.any((p) => p.id == pgId);
  bool isSelectedForCompare(String pgId) => _compareIds.contains(pgId);

  List<PgModel> get compareList {
    final map = <String, PgModel>{};
    for (final pg in [..._favourites, ..._allPgs, ..._nearbyPgs]) {
      if (_compareIds.contains(pg.id)) {
        map[pg.id] = pg;
      }
    }
    return map.values.toList();
  }

  void toggleCompare(String pgId) {
    if (_compareIds.contains(pgId)) {
      _compareIds.remove(pgId);
    } else {
      _compareIds.add(pgId);
    }
    notifyListeners();
  }

  void clearCompare() {
    _compareIds.clear();
    notifyListeners();
  }

  Future<void> fetchNearbyPgs(double lat, double lng, {double radius = 10}) async {
    _loadingNearby = true;
    _nearbyError = null;
    notifyListeners();

    try {
      final res = await ApiService.getNearbyPgs(lat: lat, lng: lng, radiusKm: radius);
      final list = (res['pgs'] as List<dynamic>? ?? [])
          .map((e) => PgModel.fromJson(e as Map<String, dynamic>))
          .toList();
      _nearbyPgs = list;
    } catch (e) {
      _nearbyError = e.toString();
    } finally {
      _loadingNearby = false;
      notifyListeners();
    }
  }

  Future<void> fetchAllPgs({
    String? gender,
    String? roomType,
    String? food,
    String? sharing,
    String? minRent,
    String? maxRent,
    String? q,
    String? sort,
  }) async {
    _loadingAll = true;
    _allError = null;
    notifyListeners();

    try {
      final res = await ApiService.getAllPgs(
        gender: gender,
        roomType: roomType,
        food: food,
        sharing: sharing,
        minRent: minRent,
        maxRent: maxRent,
        q: q,
        sort: sort,
      );
      _allPgs = (res['pgs'] as List<dynamic>? ?? [])
          .map((e) => PgModel.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (e) {
      _allError = e.toString();
    } finally {
      _loadingAll = false;
      notifyListeners();
    }
  }

  Future<void> fetchPgOfTheWeekAndLatestWidget() async {
    try {
      final weekRes = await ApiService.getPgOfTheWeek();
      if (weekRes['pg'] != null) {
        _pgOfTheWeek = PgModel.fromJson(weekRes['pg']);
      }
      final latestRes = await ApiService.getLatestPg();
      final latestPg =
          latestRes['pg'] != null ? PgModel.fromJson(latestRes['pg']) : null;
      await WidgetService.updateWidget(latestPg: latestPg);
      notifyListeners();
    } catch (_) {}
  }

  Future<void> fetchFavourites() async {
    _loadingFavs = true;
    _favError = null;
    notifyListeners();

    try {
      final res = await ApiService.getFavourites();
      _favourites = (res['favourites'] as List<dynamic>? ?? [])
          .map((e) => PgModel.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (e) {
      _favError = e.toString();
    } finally {
      _loadingFavs = false;
      notifyListeners();
    }
  }

  Future<void> toggleFavourite(PgModel pg) async {
    final currentlyFav = isFavourite(pg.id);
    if (currentlyFav) {
      _favourites.removeWhere((p) => p.id == pg.id);
      notifyListeners();
      try {
        await ApiService.removeFavourite(pg.id);
      } catch (_) {
        _favourites.add(pg);
        notifyListeners();
      }
    } else {
      _favourites.add(pg);
      notifyListeners();
      try {
        await ApiService.addFavourite(pg.id);
      } catch (_) {
        _favourites.removeWhere((p) => p.id == pg.id);
        notifyListeners();
      }
    }
  }

  Future<PgModel?> fetchPgById(String id) async {
    final res = await ApiService.getPgById(id);
    if (res['pg'] != null) {
      return PgModel.fromJson(res['pg']);
    }
    return null;
  }

  Future<PgModel?> addReview({
    required String pgId,
    required int rating,
    required String comment,
  }) async {
    final res = await ApiService.addReview(
      pgId: pgId,
      rating: rating,
      comment: comment,
    );
    if (res['pg'] != null) {
      return PgModel.fromJson(res['pg']);
    }
    return null;
  }

  Future<void> fetchOwnerDashboard(String? pgId) async {
    _loadingOwner = true;
    _ownerError = null;
    notifyListeners();

    try {
      if (pgId != null && pgId.isNotEmpty) {
        final res = await ApiService.getPgById(pgId);
        if (res['pg'] != null) {
          _ownerPg = PgModel.fromJson(res['pg']);
        }
      } else {
        final meRes = await ApiService.getMe();
        final pgJson = meRes['user']?['pg'];
        if (pgJson is Map<String, dynamic>) {
          _ownerPg = PgModel.fromJson(pgJson);
        } else {
          _ownerPg = null;
        }
      }

      final countRes = await ApiService.getOwnerFavouriteCount();
      _ownerFavouriteCount = countRes['favouriteCount'] ?? 0;
    } catch (e) {
      _ownerError = e.toString();
    } finally {
      _loadingOwner = false;
      notifyListeners();
    }
  }

  Future<bool> saveOwnerPg({
    String? pgId,
    required Map<String, String> fields,
    required List<XFile> photos,
  }) async {
    _loadingOwner = true;
    _ownerError = null;
    notifyListeners();

    try {
      final res = pgId == null
          ? await ApiService.createPg(fields: fields, photos: photos)
          : await ApiService.updatePg(pgId: pgId, fields: fields, newPhotos: photos);
      if (res['pg'] != null) {
        _ownerPg = PgModel.fromJson(res['pg']);
        await WidgetService.updateWidget(latestPg: _ownerPg);
      }
      _loadingOwner = false;
      notifyListeners();
      return true;
    } catch (e) {
      _ownerError = e.toString();
      _loadingOwner = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> deleteOwnerPg(String pgId) async {
    _loadingOwner = true;
    _ownerError = null;
    notifyListeners();

    try {
      await ApiService.deletePg(pgId);
      _ownerPg = null;
      _ownerFavouriteCount = 0;
      await WidgetService.updateWidget(latestPg: null);
      _loadingOwner = false;
      notifyListeners();
      return true;
    } catch (e) {
      _ownerError = e.toString();
      _loadingOwner = false;
      notifyListeners();
      return false;
    }
  }
}
