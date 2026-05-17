import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:movie_discovery/data/datasources/local_movie_data_source.dart';
import 'package:movie_discovery/data/repositories/movie_repository_impl.dart';
import 'package:movie_discovery/domain/entities/movie.dart';
import 'package:movie_discovery/domain/repositories/movie_repository.dart';

final localMovieDataSourceProvider = Provider<LocalMovieDataSource>((ref) {
  return LocalMovieDataSource();
});

final movieRepositoryProvider = Provider<MovieRepository>((ref) {
  final dataSource = ref.watch(localMovieDataSourceProvider);
  return MovieRepositoryImpl(dataSource);
});

// Movie List Pagination Provider
class MovieListNotifier extends StateNotifier<AsyncValue<List<Movie>>> {
  MovieListNotifier(this.ref) : super(const AsyncValue.loading()) {
    fetchMovies();
  }

  final Ref ref;
  int _page = 1;
  bool _hasMore = true;
  bool _isFetching = false;

  bool get isFetching => _isFetching;
  bool get hasMore => _hasMore;

  Future<void> fetchMovies({bool isRefresh = false}) async {
    if (_isFetching) return;

    if (isRefresh) {
      _page = 1;
      _hasMore = true;
      state = const AsyncValue.loading();
    }

    if (!_hasMore) return;

    _isFetching = true;
    // For UI updates if we want to show a spinner at the bottom specifically, 
    // although simply preventing duplicate calls is usually enough.
    // Riverpod 2.0+ handles this via `AsyncValue.isRefreshing` etc.
    
    try {
      final repository = ref.read(movieRepositoryProvider);
      final newMovies = await repository.getMovies(page: _page);
      
      if (newMovies.isEmpty) {
        _hasMore = false;
      } else {
        _page++;
      }

      state = AsyncValue.data([
        if (!isRefresh && state is AsyncData) ...state.value!,
        ...newMovies,
      ]);
    } catch (e, stack) {
      state = AsyncValue.error(e, stack);
    } finally {
      _isFetching = false;
    }
  }
}

final movieListProvider = StateNotifierProvider<MovieListNotifier, AsyncValue<List<Movie>>>((ref) {
  return MovieListNotifier(ref);
});

// Search Provider
final searchQueryProvider = StateProvider<String>((ref) => '');

final searchMoviesProvider = FutureProvider<List<Movie>>((ref) async {
  final query = ref.watch(searchQueryProvider);
  if (query.isEmpty) return [];
  final repository = ref.watch(movieRepositoryProvider);
  return repository.searchMovies(query);
});

// Favorites Provider
final favoritesProvider = FutureProvider<List<Movie>>((ref) async {
  final repository = ref.watch(movieRepositoryProvider);
  return repository.getFavorites();
});

// isFavorite Provider
final isFavoriteProvider = FutureProvider.family<bool, int>((ref, movieId) async {
  final repository = ref.watch(movieRepositoryProvider);
  return repository.isFavorite(movieId);
});
