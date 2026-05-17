import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:movie_discovery/presentation/providers/movie_providers.dart';
import 'package:movie_discovery/presentation/widgets/movie_card.dart';
import 'package:movie_discovery/presentation/screens/movie_detail_screen.dart';

class MovieListScreen extends ConsumerStatefulWidget {
  const MovieListScreen({super.key});

  @override
  ConsumerState<MovieListScreen> createState() => _MovieListScreenState();
}

class _MovieListScreenState extends ConsumerState<MovieListScreen> {
  final ScrollController _scrollController = ScrollController();
  
  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_scrollController.position.pixels >= _scrollController.position.maxScrollExtent - 200) {
      final notifier = ref.read(movieListProvider.notifier);
      if (notifier.isFetching) return;
      
      notifier.fetchMovies();
    }
  }

  Future<void> _onRefresh() async {
    await ref.read(movieListProvider.notifier).fetchMovies(isRefresh: true);
  }

  @override
  Widget build(BuildContext context) {
    final moviesState = ref.watch(movieListProvider);

    return RefreshIndicator(
      onRefresh: _onRefresh,
      child: moviesState.when(
        data: (movies) {
          if (movies.isEmpty) {
            return const Center(child: Text('No movies found.'));
          }
          return ListView.builder(
            controller: _scrollController,
            itemCount: movies.length + 1,
            itemBuilder: (context, index) {
              if (index < movies.length) {
                final movie = movies[index];
                return MovieCard(
                  movie: movie,
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (context) => MovieDetailScreen(movie: movie),
                      ),
                    );
                  },
                );
              } else {
                // Show loading indicator at the bottom if fetch is available
                final hasMore = ref.read(movieListProvider.notifier).hasMore;
                return hasMore
                    ? const Padding(
                        padding: EdgeInsets.all(32.0),
                        child: Center(
                            child: CircularProgressIndicator(
                                color: Color(0xFFE50914))),
                      )
                    : const SizedBox(height: 32);
              }
            },
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stack) => Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text('Error: $error'),
              ElevatedButton(
                onPressed: _onRefresh,
                child: const Text('Retry'),
              )
            ],
          ),
        ),
      ),
    );
  }
}
