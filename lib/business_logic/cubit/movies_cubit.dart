import 'package:bloc/bloc.dart';
import 'package:meta/meta.dart';
import 'package:my_movie/data/models/movies.dart';
import 'package:my_movie/data/repository/movies_repository.dart';

part 'movies_state.dart';

class MoviesCubit extends Cubit<MoviesState> {
  final MoviesRepository moviesRepository;
  int _currentPage = 0;
  int _totalPages = 1;
  bool _isFetching = false;

  MoviesCubit(this.moviesRepository) : super(const MoviesInitial());

  Future<void> getAllMovies() async {
    if (_isFetching) return;

    _isFetching = true;
    emit(const MoviesLoading());

    try {
      final moviePage = await moviesRepository.getAllMovies(page: 1);

      // _isFetching = false;

      if (moviePage == null) {
        emit(const MoviesError('Failed to load movies.'));
        return;
      } else {
        _currentPage = moviePage.page ?? 1;
        _totalPages = moviePage.totalPages ?? 1;

        emit(
          MovieLoaded(
            movies: moviePage.results ?? [],
            hasReachedMax: _currentPage >= _totalPages,
            isLoadingMore: false,
          ),
        );
      }
    } catch (e) {
      emit(MoviesError(e.toString()));
    } finally {
      _isFetching = false;
    }
  }

  Future<void> loadMoreMovies() async {
    if (_isFetching || state is! MovieLoaded) return;

    final currentState = state as MovieLoaded;
    if (currentState.hasReachedMax) return;

    _isFetching = true;
    emit(
      MovieLoaded(
        movies: currentState.movies,
        hasReachedMax: currentState.hasReachedMax,
        isLoadingMore: true,
      ),
    );

    final nextPage = _currentPage + 1;
    final moviePage = await moviesRepository.getAllMovies(page: nextPage);

    _isFetching = false;

    if (moviePage == null) {
      emit(
        MovieLoaded(
          movies: currentState.movies,
          hasReachedMax: currentState.hasReachedMax,
          isLoadingMore: false,
        ),
      );
      return;
    }

    _currentPage = moviePage.page ?? nextPage;
    _totalPages = moviePage.totalPages ?? _totalPages;

    emit(
      MovieLoaded(
        movies: [...currentState.movies, ...?moviePage.results],
        hasReachedMax: _currentPage >= _totalPages,
        isLoadingMore: false,
      ),
    );
  }
}
