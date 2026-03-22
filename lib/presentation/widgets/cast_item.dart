import 'package:flutter/material.dart';
import 'package:my_movie/constants/my_colors.dart';
import 'package:my_movie/data/models/movie_cast.dart';

class CastItem extends StatelessWidget {
  const CastItem({super.key, required this.cast});

  final Cast cast;

  @override
  Widget build(BuildContext context) {
    final hasProfile = cast.profilePath?.isNotEmpty ?? false;

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: MyColors.myBlue,
        borderRadius: BorderRadius.circular(16),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.all(12),
        leading: CircleAvatar(
          radius: 28,
          backgroundColor: MyColors.myWhite,
          backgroundImage: hasProfile
              ? NetworkImage('https://image.tmdb.org/t/p/w185${cast.profilePath}')
              : null,
          child: hasProfile
              ? null
              : const Icon(Icons.person, color: MyColors.myBlue),
        ),
        title: Text(
          cast.name ?? 'Unknown',
          style: const TextStyle(
            color: MyColors.myWhite,
            fontWeight: FontWeight.bold,
          ),
        ),
        subtitle: Text(
          cast.character ?? 'Unknown character',
          style: const TextStyle(color: Colors.white70),
        ),
      ),
    );
  }
}
