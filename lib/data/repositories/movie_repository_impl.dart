import 'package:movie_discovery/domain/entities/movie.dart';
import 'package:movie_discovery/domain/repositories/movie_repository.dart';
import 'package:movie_discovery/data/datasources/local_movie_data_source.dart';

class MovieRepositoryImpl implements MovieRepository {
  final LocalMovieDataSource _dataSource;

  MovieRepositoryImpl(this._dataSource);

  @override
  Future<List<Movie>> getMovies({int page = 1, int limit = 10}) async {
    await Future.delayed(const Duration(milliseconds: 800));
    final movies = await _dataSource.getMovies();
    final startIndex = (page - 1) * limit;
    if (startIndex >= movies.length) {
      return [];
    }
    final endIndex = startIndex + limit;
    return movies.sublist(startIndex, endIndex > movies.length ? movies.length : endIndex);
  }

  @override
  Future<List<Movie>> searchMovies(String query) async {
    await Future.delayed(const Duration(milliseconds: 500));
    final movies = await _dataSource.getMovies();
    if (query.isEmpty) return [];
    return movies.where((movie) => movie.title.toLowerCase().contains(query.toLowerCase())).toList();
  }

  @override
  Future<List<Movie>> getFavorites() async {
    final movies = await _dataSource.getMovies();
    final favoriteIds = await _dataSource.getFavoriteIds();
    return movies.where((movie) => favoriteIds.contains(movie.id)).toList();
  }

  @override
  Future<bool> isFavorite(int movieId) async {
    final favoriteIds = await _dataSource.getFavoriteIds();
    return favoriteIds.contains(movieId);
  }

  @override
  Future<void> toggleFavorite(Movie movie) async {
    final favoriteIds = await _dataSource.getFavoriteIds();
    if (favoriteIds.contains(movie.id)) {
      favoriteIds.remove(movie.id);
    } else {
      favoriteIds.add(movie.id);
    }
    await _dataSource.saveFavoriteIds(favoriteIds);
  }
}