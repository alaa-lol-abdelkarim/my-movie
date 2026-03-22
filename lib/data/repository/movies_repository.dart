import 'package:my_movie/data/models/movies.dart';
import 'package:my_movie/data/models/movie_cast.dart';
import 'package:my_movie/data/web_services/movie_web_services.dart';

class MoviesRepository {
  final MovieWebServices movieWebServices;

  MoviesRepository(this.movieWebServices);

  final Map<int, Movie?> _cachedPages = {};

  Future<Movie?> getAllMovies({int page = 1}) async {
    if (_cachedPages.containsKey(page)) {
      return _cachedPages[page];
    }
    final movies = await movieWebServices.getAllMovies(page: page);

    if (movies != null) {
      _cachedPages[page] = movies;
    }
    return movies;
  }

  Future<List<Cast>> getMovieCast(int movieId) async {
    final castResponse = await movieWebServices.getMovieCast(movieId);
    return castResponse?.cast ?? [];
  }

  void clearCache() {
    _cachedPages.clear();

    if (_cachedPages.length > 5) {
      _cachedPages.remove(_cachedPages.keys.first);
    }
  }
}
