import 'package:hive/hive.dart';
import 'package:my_movie/data/models/movies.dart';
import 'package:my_movie/data/models/movie_cast.dart';
import 'package:my_movie/data/web_services/movie_web_services.dart';

class MoviesRepository {
  final MovieWebServices movieWebServices;
  final Box _moviesBox = Hive.box('movies_box');

  MoviesRepository(this.movieWebServices);

  Future<Movie?> getAllMovies({int page = 1}) async {
    try {
      final movies = await movieWebServices.getAllMovies(page: page);

      if (movies != null) {
        await _moviesBox.put('cached_movies_page_$page', movies.toJson());
        return movies;
      }
    } catch (e) {
      print("Offline mode or Network Error: $e");
    }
    final cachedData = _moviesBox.get('cached_movies_page_$page');
    if (cachedData != null) {
      try {
        return Movie.fromJson(Map<String, dynamic>.from(cachedData));
      } catch (parseError) {
        print("Parse Error: $parseError");
        return null;
      }
    }
    return null;
  }

  Future<List<Cast>> getMovieCast(int movieId) async {
    try {
      final castResponse = await movieWebServices.getMovieCast(movieId);

      if (castResponse != null) {
        await _moviesBox.put('cached_cast_$movieId', castResponse.toJson());
        return castResponse.cast ?? [];
      }
    } catch (e) {
      print("Cast Fetch Error: $e");
    }
    final cachedData = _moviesBox.get('cached_cast_$movieId');
    if (cachedData != null) {
      final cachedCast = MovieCast.fromJson(
        Map<String, dynamic>.from(cachedData),
      );
      return cachedCast.cast ?? [];
    }
    return [];
  }
}
