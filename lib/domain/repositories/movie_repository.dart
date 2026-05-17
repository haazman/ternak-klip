import 'package:movie_discovery/domain/entities/movie.dart';

abstract class MovieRepository {
  Future<List<Movie>> getMovies({int page = 1, int limit = 10});
  Future<List<Movie>> searchMovies(String query);
  Future<List<Movie>> getFavorites();
  Future<void> toggleFavorite(Movie movie);
  Future<bool> isFavorite(int movieId);
}