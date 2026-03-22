part of 'movies_cubit.dart';

@immutable
abstract class MoviesState {
  final List<Results> movies;
  final bool hasReachedMax;
  final bool isLoadingMore;

  const MoviesState({
    this.movies = const [],
    this.hasReachedMax = false,
    this.isLoadingMore = false,
  });
}

class MoviesInitial extends MoviesState {
  const MoviesInitial();
}

class MoviesLoading extends MoviesState {
  const MoviesLoading();
}

class MovieLoaded extends MoviesState {
  const MovieLoaded({
    required super.movies,
    required super.hasReachedMax,
    required super.isLoadingMore,
  });
}

class MoviesError extends MoviesState {
  final String message;

  const MoviesError(this.message);
}
