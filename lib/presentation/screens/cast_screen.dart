import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:my_movie/business_logic/cubit/cast_cubit.dart';
import 'package:my_movie/constants/my_colors.dart';
import 'package:my_movie/data/models/movie_cast.dart';
import 'package:my_movie/data/models/movies.dart';
import 'package:my_movie/presentation/widgets/cast_item.dart';

class CastScreen extends StatefulWidget {
  const CastScreen({super.key, required this.movie});

  final Results movie;

  static const String id = 'cast_screen';

  @override
  State<CastScreen> createState() => _CastScreenState();
}

class _CastScreenState extends State<CastScreen> {
  late final TextEditingController _searchController;
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _searchController = TextEditingController();
    context.read<CastCubit>().getMovieCast(widget.movie.id);
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<Cast> _getFilteredCast(List<Cast> cast) {
    final query = _searchQuery.trim().toLowerCase();
    if (query.isEmpty) return cast;

    return cast.where((member) {
      final name = member.name?.toLowerCase() ?? '';
      final character = member.character?.toLowerCase() ?? '';
      return name.contains(query) || character.contains(query);
    }).toList();
  }

  List<Cast> _getSuggestions(List<Cast> filteredCast) {
    if (_searchQuery.trim().isEmpty) return const [];
    return filteredCast.take(6).toList();
  }

  Widget _buildSearchBar() {
    return Padding(
      padding: const EdgeInsets.all(12),
      child: TextField(
        controller: _searchController,
        onChanged: (value) {
          setState(() {
            _searchQuery = value;
          });
        },
        decoration: InputDecoration(
          hintText: 'Search cast...',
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

  Widget _buildSuggestions(List<Cast> suggestions) {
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
          final member = suggestions[index];
          return ListTile(
            leading: const Icon(Icons.person, color: MyColors.myBlue),
            title: Text(
              member.name ?? '',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            subtitle: Text(
              member.character ?? '',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            onTap: () {
              _searchController.text = member.name ?? '';
              _searchController.selection = TextSelection.fromPosition(
                TextPosition(offset: _searchController.text.length),
              );
              setState(() {
                _searchQuery = member.name ?? '';
              });
            },
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Scaffold(
        appBar: AppBar(
          title: Text(
            widget.movie.title ?? 'Cast',
            style: const TextStyle(color: MyColors.myWhite),
          ),
          centerTitle: true,
          backgroundColor: MyColors.myBlue,
        ),
        body: BlocBuilder<CastCubit, CastState>(
          builder: (context, state) {
            if (state is CastLoaded) {
              final filteredCast = _getFilteredCast(state.cast);
              final suggestions = _getSuggestions(filteredCast);

              return Container(
                color: MyColors.myWhite,
                child: Column(
                  children: [
                    _buildSearchBar(),
                    if (suggestions.isNotEmpty) _buildSuggestions(suggestions),
                    Expanded(
                      child: filteredCast.isEmpty
                          ? const Center(
                              child: Text(
                                'No cast found.',
                                style: TextStyle(
                                  color: MyColors.myBlue,
                                  fontSize: 18,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            )
                          : ListView.builder(
                              itemCount: filteredCast.length,
                              itemBuilder: (context, index) {
                                return CastItem(cast: filteredCast[index]);
                              },
                            ),
                    ),
                  ],
                ),
              );
            }

            if (state is CastError) {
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
        ),
      ),
    );
  }
}
