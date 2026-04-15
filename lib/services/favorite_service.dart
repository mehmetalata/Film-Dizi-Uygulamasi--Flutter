import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/models.dart';

class FavoriteService {
  static const String _key = "favori_filmler_v2";

  static Future<void> toggleFavorite(AppModel movie) async {
    final prefs = await SharedPreferences.getInstance();
    List<String> favorites = prefs.getStringList(_key) ?? [];

    // Film zaten favori mi? (ID üzerinden kontrol)
    int index = favorites.indexWhere(
      (item) => AppModel.fromJson(jsonDecode(item)).id == movie.id,
    );

    if (index != -1) {
      favorites.removeAt(index);
    } else {
      favorites.add(jsonEncode(movie.toJson())); // Filmi paketleyip kaydet
    }
    await prefs.setStringList(_key, favorites);
  }

  static Future<List<AppModel>> getSavedFavorites() async {
    final prefs = await SharedPreferences.getInstance();
    List<String> favorites = prefs.getStringList(_key) ?? [];
    return favorites
        .map((item) => AppModel.fromJson(jsonDecode(item)))
        .toList();
  }

  static Future<bool> isFavorite(int movieId) async {
    final prefs = await SharedPreferences.getInstance();
    List<String> favorites = prefs.getStringList(_key) ?? [];
    return favorites.any(
      (item) => AppModel.fromJson(jsonDecode(item)).id == movieId,
    );
  }
}
