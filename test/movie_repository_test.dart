import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:movie_discovery/data/models/movie_model.dart';
import 'package:movie_discovery/data/repositories/movie_repository_impl.dart';
import 'package:movie_discovery/data/datasources/local_movie_data_source.dart';

class MockLocalMovieDataSource extends Mock implements LocalMovieDataSource {}

void main() {
  late MovieRepositoryImpl repository;
  late MockLocalMovieDataSource mockDataSource;

  setUp(() {
    mockDataSource = MockLocalMovieDataSource();
    repository = MovieRepositoryImpl(mockDataSource);
  });

  final tMovieModelList = [
    const MovieModel(
      id: 1,
      title: 'Inception',
      overview: 'A thief...',
      releaseDate: '2010-07-16',
      voteAverage: 8.8,
      runtime: 148,
      genres: ['Action', 'Sci-Fi'],
      posterUrl: 'https://...',
      backdropUrl: 'https://...',
    )
  ];

  group('getMovies', () {
    test('should return a list of movies when data source is successful', () async {
      // Arrange
      when(() => mockDataSource.getMovies()).thenAnswer((_) async => tMovieModelList);

      // Act
      final result = await repository.getMovies(page: 1, limit: 10);

      // Assert
      expect(result, equals(tMovieModelList));
      verify(() => mockDataSource.getMovies());
    });

    test('should return empty list when page exceeds available data', () async {
      // Arrange
      when(() => mockDataSource.getMovies()).thenAnswer((_) async => tMovieModelList);

      // Act
      final result = await repository.getMovies(page: 2, limit: 10);

      // Assert
      expect(result, isEmpty);
    });
  });
}