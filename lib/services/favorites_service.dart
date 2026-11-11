import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';
import 'package:hymnal_app/layers/data/repository/favorites_repository.dart';
import 'package:hymnal_app/layers/domain/model/favorite_hymn.dart';

class FavoritesService extends ChangeNotifier {
  final FavoritesRepository _repository = GetIt.I<FavoritesRepository>();

  List<FavoriteHymn> _favorites = [];
  bool _isLoading = false;

  /// La lista en memoria ya se leyó al menos una vez.
  bool _loaded = false;
  Future<void>? _firstLoad;

  List<FavoriteHymn> get favorites => _favorites;
  bool get isLoading => _isLoading;

  Future<void> loadFavorites() async {
    _isLoading = true;
    notifyListeners();

    _favorites = await _repository.getFavorites();
    _loaded = true;

    _isLoading = false;
    notifyListeners();
  }

  /// Primera lectura para [isFavorite]: avisa solo al terminar (un aviso
  /// antes de empezar haría que los oyentes volvieran a consultar).
  Future<void> _readFirst() async {
    final favorites = await _repository.getFavorites();
    if (_loaded) return; // loadFavorites() llegó antes.
    _favorites = favorites;
    _loaded = true;
    notifyListeners();
  }

  Future<void> addFavorite(
    String hymnalId,
    int hymnNumber,
    String title,
  ) async {
    final favorite = FavoriteHymn(
      hymnalId: hymnalId,
      hymnNumber: hymnNumber,
      title: title,
      addedAt: DateTime.now(),
      orderIndex: _favorites.length,
    );

    await _repository.addFavorite(favorite);
    await loadFavorites();
  }

  Future<void> removeFavorite(String hymnalId, int hymnNumber) async {
    await _repository.removeFavorite(hymnalId, hymnNumber);
    await loadFavorites();
  }

  Future<void> clearFavorites() async {
    await _repository.clearFavorites();
    await loadFavorites();
  }

  /// Consulta la lista en memoria (la carga la primera vez), sin leer y
  /// decodificar las preferencias en cada consulta.
  Future<bool> isFavorite(String hymnalId, int hymnNumber) async {
    if (!_loaded) {
      try {
        await (_firstLoad ??= _readFirst());
      } catch (e) {
        _firstLoad = null; // Se reintenta en la próxima consulta.
        debugPrint('[FavoritesService] No se pudieron leer: $e');
        return false;
      }
    }
    return _favorites.any(
      (f) => f.hymnalId == hymnalId && f.hymnNumber == hymnNumber,
    );
  }

  Future<void> toggleFavorite(
    String hymnalId,
    int hymnNumber,
    String title,
  ) async {
    final isFav = await isFavorite(hymnalId, hymnNumber);
    if (isFav) {
      await removeFavorite(hymnalId, hymnNumber);
    } else {
      await addFavorite(hymnalId, hymnNumber, title);
    }
  }

  /// Mueve el favorito de [oldIndex] a [newIndex].
  ///
  /// [newIndex] ya viene ajustado para la lista sin el elemento movido
  /// (semántica de `ReorderableListView.onReorderItem`).
  Future<void> reorderFavorites(int oldIndex, int newIndex) async {
    final item = _favorites.removeAt(oldIndex);
    _favorites.insert(newIndex, item);

    for (int i = 0; i < _favorites.length; i++) {
      _favorites[i] = FavoriteHymn(
        hymnalId: _favorites[i].hymnalId,
        hymnNumber: _favorites[i].hymnNumber,
        title: _favorites[i].title,
        addedAt: _favorites[i].addedAt,
        orderIndex: i,
      );
    }

    await _repository.reorderFavorites(_favorites);
    notifyListeners();
  }
}
