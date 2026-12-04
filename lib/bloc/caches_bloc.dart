import 'dart:async';

import 'package:flutter_geogame/config/data_source.dart';
import 'package:flutter_geogame/data/mock_route_loader.dart';
import 'package:flutter_geogame/models/cache.dart';
import 'package:flutter_geogame/models/caches.dart';
import 'package:flutter_geogame/models/team.dart';
import 'package:rxdart/rxdart.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'bloc_base.dart';

class CachesBloc extends BlocBase {
  static final CachesBloc _cachesBlocSingleton = new CachesBloc._internal();
  factory CachesBloc() {
    return _cachesBlocSingleton;
  }
  CachesBloc._internal();

  CollectionReference _collRef;
  StreamSubscription<QuerySnapshot> _firebaseSub;
  int _loadGeneration = 0;
  bool _useFirebase = DataSourceConfig.useFirebaseByDefault;
  Caches _caches = Caches();
  final _caches$ = BehaviorSubject<Caches>.seeded(Caches());

  String _teamId = Team.idString(TeamsIdList.all); //'all';

  bool get useFirebase => _useFirebase;

  /// false 載入本地港島示範路線；true 聽 Firestore `caches`。
  set useFirebase(bool value) {
    if (_useFirebase == value) {
      return;
    }
    _useFirebase = value;
    _reload();
  }

  CollectionReference get _cachesCollection {
    if (_collRef == null) {
      _collRef = Firestore.instance.collection('caches');
    }
    return _collRef;
  }

  void readcaches() {
    _reload();
  }

  void _reload() {
    _loadGeneration += 1;
    int generation = _loadGeneration;
    _cancelFirebase();
    _caches.clear();
    _fillCacheStream();
    if (_useFirebase) {
      _listenFirebase();
    } else {
      _loadMockCaches(generation);
    }
  }

  void _listenFirebase() {
    _cancelFirebase();
    _firebaseSub = _cachesCollection.snapshots().listen(_snapMarker,
        onError: (error) {
      print('Firebase read failed: $error');
    });
  }

  void _cancelFirebase() {
    if (_firebaseSub != null) {
      _firebaseSub.cancel();
      _firebaseSub = null;
    }
  }

  void _loadMockCaches(int generation) {
    MockRouteLoader.loadHongKongRoute().then((List<Cache> loaded) {
      if (generation != _loadGeneration || _useFirebase) {
        return;
      }
      _caches.clear();
      for (var cache in loaded) {
        _caches.add(cache);
      }
      _fillCacheStream();
    }).catchError((error) {
      print('Mock route load failed: $error');
    });
  }

  void _snapMarker(QuerySnapshot snapShot) {
    if (!_useFirebase) {
      return;
    }
    var documents = snapShot.documents;
    if (documents.length > 0) {
      _caches.clear();
      for (var document in documents) {
        Cache _newCache = Cache.fromSnapshot(document);
        _caches.add(_newCache);
      }
      _fillCacheStream();
    }
  }

  void _fillCacheStream() {
    Caches _filterdCaches = Caches();
    for (var cache in _caches.list) {
      if (cache.found || cache.visible) {
        if (cache.schow_for == _teamId ||
            cache.schow_for == Team.idString(TeamsIdList.all) ||
            cache.found ||
            cache.is_final) {
          _filterdCaches.add(cache);
        }
      }
    }
    _caches$.add(_filterdCaches);
  }

  Caches get caches => _caches;

  Stream<Caches> get caches$ => _caches$.stream;

  set teamId(String _id) {
    _teamId = _id;
    if (_useFirebase) {
      if (_firebaseSub == null) {
        _listenFirebase();
      } else {
        _fillCacheStream();
      }
    } else {
      _fillCacheStream();
    }
  }

  void setVisibleByCode(String _code) {
    Cache _upCache = _caches.findByCode(_code);
    if (_upCache != null) {
      _upCache.visible = true;
      _upCache.schow_for = _teamId;
      saveCache(_upCache);
    }
  }

  void setCacheFound(Cache _cache) {
    Cache _upCache = _cache;
    if (!_upCache.found) {
      _upCache.found = true;
      _upCache.found_by = _teamId;
      saveCache(_upCache);
    }
  }

  void saveCache(Cache _updCache) {
    if (_useFirebase) {
      _cachesCollection
          .document(_updCache.id)
          .updateData(_updCache.toDocument());
    } else {
      _fillCacheStream();
    }
  }

  @override
  void dispose() {
    _cancelFirebase();
    _caches$.distinct();
    super.dispose();
  }
}
