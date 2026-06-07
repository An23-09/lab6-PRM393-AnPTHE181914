import 'package:flutter/material.dart';

import '../data/movie_data.dart';
import '../models/movie.dart';
import '../utils/constants.dart';
import '../widgets/movie_card.dart';

class GenreScreen extends StatefulWidget {
  const GenreScreen({super.key});

  @override
  State<GenreScreen> createState() => _GenreScreenState();
}

class _GenreScreenState extends State<GenreScreen> {
  String searchQuery = "";

  String selectedSort = "A-Z";

  final Set<String> selectedGenres = {};

  List<Movie> getVisibleMovies() {
    List<Movie> movies = allMovies.where((movie) {
      bool matchSearch = movie.title
          .toLowerCase()
          .contains(searchQuery.toLowerCase());

      bool matchGenre =
          selectedGenres.isEmpty ||
              movie.genres.any(
                    (g) => selectedGenres.contains(g),
              );

      return matchSearch && matchGenre;
    }).toList();

    switch (selectedSort) {
      case "A-Z":
        movies.sort((a, b) => a.title.compareTo(b.title));
        break;

      case "Z-A":
        movies.sort((a, b) => b.title.compareTo(a.title));
        break;

      case "Year":
        movies.sort((a, b) => b.year.compareTo(a.year));
        break;

      case "Rating":
        movies.sort((a, b) => b.rating.compareTo(a.rating));
        break;
    }

    return movies;
  }

  @override
  Widget build(BuildContext context) {
    final visibleMovies = getVisibleMovies();

    return Scaffold(
      appBar: AppBar(
        title: const Text("Movie Browser"),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              const Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  "Find a Movie",
                  style: TextStyle(
                    fontSize: 30,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),

              const SizedBox(height: 16),

              TextField(
                decoration: InputDecoration(
                  hintText: "Search movie...",
                  prefixIcon:
                  const Icon(Icons.search),
                  border: OutlineInputBorder(
                    borderRadius:
                    BorderRadius.circular(20),
                  ),
                ),
                onChanged: (value) {
                  setState(() {
                    searchQuery = value;
                  });
                },
              ),

              const SizedBox(height: 16),

              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: genres.map((genre) {
                  return FilterChip(
                    label: Text(genre),
                    selected:
                    selectedGenres.contains(genre),
                    onSelected: (_) {
                      setState(() {
                        if (selectedGenres
                            .contains(genre)) {
                          selectedGenres.remove(genre);
                        } else {
                          selectedGenres.add(genre);
                        }
                      });
                    },
                  );
                }).toList(),
              ),

              const SizedBox(height: 16),

              Row(
                children: [
                  const Text(
                    "Sort:",
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(width: 10),

                  DropdownButton<String>(
                    value: selectedSort,
                    items: sortOptions.map((option) {
                      return DropdownMenuItem(
                        value: option,
                        child: Text(option),
                      );
                    }).toList(),
                    onChanged: (value) {
                      setState(() {
                        selectedSort = value!;
                      });
                    },
                  ),

                  const Spacer(),

                  Text(
                    "${visibleMovies.length} movies",
                  ),
                ],
              ),

              const SizedBox(height: 12),

              Expanded(
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    if (constraints.maxWidth < 800) {
                      return ListView.builder(
                        itemCount:
                        visibleMovies.length,
                        itemBuilder:
                            (context, index) {
                          return MovieCard(
                            movie:
                            visibleMovies[index],
                          );
                        },
                      );
                    }

                    return GridView.count(
                      crossAxisCount: 2,
                      crossAxisSpacing: 12,
                      mainAxisSpacing: 12,
                      childAspectRatio: 2.2,
                      children: visibleMovies
                          .map(
                            (movie) => MovieCard(
                          movie: movie,
                        ),
                      )
                          .toList(),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}