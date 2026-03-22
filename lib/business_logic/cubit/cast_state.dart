part of 'cast_cubit.dart';

@immutable
abstract class CastState {
  final List<Cast> cast;

  const CastState({this.cast = const []});
}

class CastInitial extends CastState {
  const CastInitial();
}

class CastLoading extends CastState {
  const CastLoading();
}

class CastLoaded extends CastState {
  const CastLoaded(List<Cast> cast) : super(cast: cast);
}

class CastError extends CastState {
  final String message;

  const CastError(this.message);
}
