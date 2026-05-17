import 'dart:convert';
import 'package:flutter/services.dart';
import 'package:movie_discovery/data/models/movie_model.dart';
import 'package:shared_preferences/shared_preferences.dart';

class LocalMovieDataSource {
  static const String _favoritesKey = 'favorite_movies';

  Future<List<MovieModel>> getMovies() async {
    final String response = await rootBundle.loadString('assets/data/movies.json');
    final data = json.decode(response) as List<dynamic>;
    return data.map((e) => MovieModel.fromJson(e)).toList();
  }

  Future<List<int>> getFavoriteIds() async {
    final prefs = await SharedPreferences.getInstance();
    final List<String> favorites = prefs.getStringList(_favoritesKey) ?? [];
    return favorites.map((e) => int.parse(e)).toList();
  }

  Future<void> saveFavoriteIds(List<int> ids) async {
    final prefs = await SharedPreferences.getInstance();
    final List<String> stringIds = ids.map((e) => e.toString()).toList();
    await prefs.setStringList(_favoritesKey, stringIds);
  }
}