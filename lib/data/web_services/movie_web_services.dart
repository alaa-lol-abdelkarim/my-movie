import 'package:my_movie/constants/strings.dart';
import 'package:dio/dio.dart';
import 'package:my_movie/data/models/movie_cast.dart';
import 'package:my_movie/data/models/movies.dart';

class MovieWebServices {
  late Dio dio;

  MovieWebServices() {
    BaseOptions options = BaseOptions(
      baseUrl: baseURL,
      receiveDataWhenStatusError: true,
      connectTimeout: const Duration(seconds: 20),
      receiveTimeout: const Duration(seconds: 20),

      queryParameters: {'api_key': 'afb87346781437de73df8b2c7d525114'},
    );

    dio = Dio(options);
  }

  Future<Movie?> getAllMovies({int page = 1}) async {
    try {
      final response = await dio.get(
        'popular',
        queryParameters: {'page': page},
      );

      return Movie.fromJson(response.data as Map<String, dynamic>);
    } catch (e) {
      print(e.toString());
      return null;
    }
  }

  Future<MovieCast?> getMovieCast(int movieId) async {
    try {
      final response = await dio.get('$movieId/credits');
      return MovieCast.fromJson(response.data as Map<String, dynamic>);
    } catch (e) {
      print(e.toString());
      return null;
    }
  }
}
