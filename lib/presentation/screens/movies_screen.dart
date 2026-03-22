import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:my_movie/data/models/movies.dart';
import 'package:my_movie/constants/my_colors.dart';
import 'package:my_movie/business_logic/cubit/movies_cubit.dart';

import '../widgets/movie_item.dart';

class MoviesScreen extends StatefulWidget {
  const MoviesScreen({super.key});

  static const String id = 'movies_screen';

  @override
  State<MoviesScreen> createState() => _MoviesScreenState();
}

class _MoviesScreenState extends State<MoviesScreen> {
  late final ScrollController _scrollController;
  late final TextEditingController _searchController;
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _scrollController = ScrollController()..addListener(_onScroll);
    _searchController = TextEditingController();
    BlocProvider.of<MoviesCubit>(context).getAllMovies();
  }

  @override
  void dispose() {
    _searchController.dispose();
    _scrollController
      ..removeListener(_onScroll)
      ..dispose();
    super.dispose();
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;
    if (_searchQuery.trim().isNotEmpty) return;

    final threshold = _scrollController.position.maxScrollExtent * 0.9;
    if (_scrollController.position.pixels >= threshold) {
      context.read<MoviesCubit>().loadMoreMovies();
    }
  }

  Widget buildBlocWidget() {
    return BlocBuilder<MoviesCubit, MoviesState>(
      builder: (context, state) {
        if (state is MovieLoaded) {
          final filteredMovies = _getFilteredMovies(state.movies);
          final suggestions = _getSuggestions(filteredMovies);
          return buildSearchAndMovies(
            filteredMovies: filteredMovies,
            suggestions: suggestions,
            isLoadingMore: state.isLoadingMore,
          );
        }

        if (state is MoviesError) {
          return Center(
            child: Text(
              state.message,
              style: const TextStyle(
                color: MyColors.myBlue,
                fontSize: 18,
                fontWeight: FontWeight.w600,
              ),
            ),
          );
        }

        return const Center(
          child: CircularProgressIndicator(color: MyColors.myBlue),
        );
      },
    );
  }

  List<Results> _getFilteredMovies(List<Results> movies) {
    final query = _searchQuery.trim().toLowerCase();
    if (query.isEmpty) return movies;

    return movies.where((movie) {
      final title = movie.title?.toLowerCase() ?? '';
      return title.contains(query);
    }).toList();
  }

  List<Results> _getSuggestions(List<Results> filteredMovies) {
    if (_searchQuery.trim().isEmpty) return const [];
    return filteredMovies.take(6).toList();
  }

  Widget buildSearchAndMovies({
    required List<Results> filteredMovies,
    required List<Results> suggestions,
    required bool isLoadingMore,
  }) {
    return Container(
      color: MyColors.myWhite,
      child: Column(
        children: [
          buildSearchBar(),
          if (suggestions.isNotEmpty) buildSuggestionsList(suggestions),
          Expanded(
            child: filteredMovies.isEmpty
                ? const Center(
                    child: Text(
                      'No movies found.',
                      style: TextStyle(
                        color: MyColors.myBlue,
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  )
                : buildMoviesList(filteredMovies, isLoadingMore),
          ),
        ],
      ),
    );
  }

  Widget buildSearchBar() {
    return Padding(
      padding: const EdgeInsets.all(12),
      child: TextField(
        style: TextStyle(color: Colors.grey.shade700),
        controller: _searchController,
        onChanged: (value) {
          setState(() {
            _searchQuery = value;
          });
        },
        decoration: InputDecoration(
          hintText: 'Search movies...',
          prefixIcon: const Icon(Icons.search, color: MyColors.myBlue),
          suffixIcon: _searchQuery.isEmpty
              ? null
              : IconButton(
                  onPressed: () {
                    _searchController.clear();
                    setState(() {
                      _searchQuery = '';
                    });
                  },
                  icon: const Icon(Icons.close, color: MyColors.myBlue),
                ),
          filled: true,
          fillColor: Colors.grey.shade100,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: BorderSide.none,
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: BorderSide(color: Colors.grey.shade300),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: const BorderSide(color: MyColors.myBlue, width: 2),
          ),
        ),
      ),
    );
  }

  Widget buildSuggestionsList(List<Results> suggestions) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: MyColors.myWhite,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade300),
      ),
      child: ListView.separated(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: suggestions.length,
        separatorBuilder: (_, __) =>
            Divider(height: 1, color: Colors.grey.shade300),
        itemBuilder: (context, index) {
          final movie = suggestions[index];
          return ListTile(
            leading: const Icon(Icons.movie, color: MyColors.myBlue),
            title: Text(
              movie.title ?? '',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(color: Colors.grey.shade700),
            ),
            onTap: () {
              _searchController.text = movie.title ?? '';
              _searchController.selection = TextSelection.fromPosition(
                TextPosition(offset: _searchController.text.length),
              );
              setState(() {
                _searchQuery = movie.title ?? '';
              });
            },
          );
        },
      ),
    );
  }

  Widget buildMoviesList(List<Results> movies, bool isLoadingMore) {
    return GridView.builder(
      controller: _scrollController,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        childAspectRatio: 2 / 3,
        crossAxisSpacing: 1,
        mainAxisSpacing: 1,
      ),
      physics: const BouncingScrollPhysics(),
      padding: EdgeInsets.zero,
      itemCount:
          movies.length + (_searchQuery.isEmpty && isLoadingMore ? 2 : 0),
      itemBuilder: (context, index) {
        if (index >= movies.length) {
          return const Center(
            child: Padding(
              padding: EdgeInsets.all(16),
              child: CircularProgressIndicator(color: MyColors.myBlue),
            ),
          );
        }

        return MovieItem(movie: movies[index]);
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Scaffold(
        appBar: AppBar(
          title: const Text(
            'Movies',
            style: TextStyle(color: MyColors.myWhite),
          ),
          centerTitle: true,
          backgroundColor: MyColors.myBlue,
        ),
        body: buildBlocWidget(),
      ),
    );
  }
}
