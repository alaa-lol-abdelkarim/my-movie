import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:my_movie/business_logic/cubit/movies_cubit.dart';
import 'package:my_movie/data/repository/movies_repository.dart';
import 'package:my_movie/data/web_services/movie_web_services.dart';
import 'package:my_movie/presentation/screens/character_screen.dart';
import 'package:my_movie/presentation/screens/movies_screen.dart';
import 'package:hive_flutter/hive_flutter.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Hive.initFlutter();
  await Hive.openBox('movies_box');
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  MyApp({super.key}) {
    moviesRepository = MoviesRepository(MovieWebServices());
    moviesCubit = MoviesCubit(moviesRepository);
  }

  late final MoviesCubit moviesCubit;
  late final MoviesRepository moviesRepository;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      theme: ThemeData.dark(),
      initialRoute: MoviesScreen.id,
      routes: {
        MoviesScreen.id: (context) => BlocProvider(
          create: (buildContext) => moviesCubit,
          child: const MoviesScreen(),
        ),
        CharacterScreen.id: (context) => const CharacterScreen(),
      },
    );
  }
}
