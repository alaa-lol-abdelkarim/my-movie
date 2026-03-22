import 'package:bloc/bloc.dart';
import 'package:meta/meta.dart';
import 'package:my_movie/data/models/movie_cast.dart';
import 'package:my_movie/data/repository/movies_repository.dart';

part 'cast_state.dart';

class CastCubit extends Cubit<CastState> {
  final MoviesRepository moviesRepository;

  CastCubit(this.moviesRepository) : super(const CastInitial());

  Future<void> getMovieCast(int? movieId) async {
    if (movieId == null) {
      emit(const CastError('This movie has no valid id.'));
      return;
    }

    emit(const CastLoading());

    try {
      final cast = await moviesRepository.getMovieCast(movieId);
      emit(CastLoaded(cast));
    } catch (_) {
      emit(const CastError('Failed to load cast.'));
    }
  }
}
