import 'package:shared_preferences/shared_preferences.dart';

class FavoritesService {
  static const String _favoritesKey = 'favorite_question_ids';

  static Future<Set<int>> getFavoriteIds() async {
    final prefs = await SharedPreferences.getInstance();

    final savedIds =
        prefs.getStringList(_favoritesKey) ?? [];

    return savedIds
        .map(int.parse)
        .toSet();
  }

  static Future<bool> isFavorite(int questionId) async {
    final favorites = await getFavoriteIds();

    return favorites.contains(questionId);
  }

  static Future<void> addFavorite(int questionId) async {
    final prefs = await SharedPreferences.getInstance();
    final favorites = await getFavoriteIds();

    favorites.add(questionId);

    await prefs.setStringList(
      _favoritesKey,
      favorites.map((id) => id.toString()).toList(),
    );
  }

  static Future<void> removeFavorite(int questionId) async {
    final prefs = await SharedPreferences.getInstance();
    final favorites = await getFavoriteIds();

    favorites.remove(questionId);

    await prefs.setStringList(
      _favoritesKey,
      favorites.map((id) => id.toString()).toList(),
    );
  }

  static Future<bool> toggleFavorite(
      int questionId,
      ) async {
    final favorites = await getFavoriteIds();

    if (favorites.contains(questionId)) {
      await removeFavorite(questionId);
      return false;
    }

    await addFavorite(questionId);
    return true;
  }

  static Future<void> clearFavorites() async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.remove(_favoritesKey);
  }
}