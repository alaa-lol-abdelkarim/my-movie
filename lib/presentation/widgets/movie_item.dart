import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:my_movie/business_logic/cubit/cast_cubit.dart';
import 'package:my_movie/business_logic/cubit/movies_cubit.dart';
import 'package:my_movie/constants/my_colors.dart';
import 'package:my_movie/data/models/movies.dart';
import 'package:my_movie/presentation/screens/cast_screen.dart';

class MovieItem extends StatelessWidget {
  const MovieItem({super.key, required this.movie});

  final Results movie;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: () {
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (_) => BlocProvider(
              create: (_) =>
                  CastCubit(context.read<MoviesCubit>().moviesRepository),
              child: CastScreen(movie: movie),
            ),
          ),
        );
      },
      child: Container(
        width: double.infinity,
        margin: const EdgeInsets.all(8),
        padding: const EdgeInsets.all(4),
        decoration: BoxDecoration(
          color: MyColors.myBlue,
          borderRadius: BorderRadius.circular(16),
        ),
        child: GridTile(
          footer: Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 10),
            color: Colors.black54,
            alignment: Alignment.bottomCenter,
            child: Text(
              '${movie.title}',
              style: const TextStyle(
                color: MyColors.myWhite,
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
              textAlign: TextAlign.center,
              overflow: TextOverflow.ellipsis,
              maxLines: 2,
              softWrap: true,
            ),
          ),
          child: Container(
            color: MyColors.myWhite,
            child: (movie.posterPath?.isNotEmpty ?? false)
                ? FadeInImage(
                    width: double.infinity,
                    height: double.infinity,
                    placeholder: const AssetImage('assets/images/loading.gif'),
                    image: NetworkImage(
                      'https://image.tmdb.org/t/p/w500${movie.posterPath}',
                    ),
                    fit: BoxFit.cover,
                  )
                : Image.asset('assets/images/loading.gif'),
          ),
        ),
      ),
    );
  }
}
