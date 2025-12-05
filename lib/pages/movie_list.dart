import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/movie_provider.dart';
import 'movie_details.dart';
import '../models/movie.dart';

class MovieListPage extends StatefulWidget {
  const MovieListPage({super.key});

  @override
  State<MovieListPage> createState() => _MovieListPageState();
}

class _MovieListPageState extends State<MovieListPage> {
  final TextEditingController _searchController = TextEditingController();
  String _query = "";

  @override
  void initState() {
    super.initState();
    Provider.of<MovieProvider>(context, listen: false).loadMovies();

    _searchController.addListener(() {
      setState(() {
        _query = _searchController.text.trim();
      });
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<Movie> _filtered(List<Movie> movies) {
    if (_query.isEmpty) return movies;
    return movies
        .where((m) => m.title.toLowerCase().contains(_query.toLowerCase()))
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Liste des Films"),
        backgroundColor: Colors.deepPurple,
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: Colors.deepPurple,
        child: const Icon(Icons.add),
        onPressed: () => _openEditDialog(context, null),
      ),
      body: Consumer<MovieProvider>(
        builder: (context, provider, child) {
          if (provider.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          final movies = _filtered(provider.movies);

          if (movies.isEmpty) {
            return const Center(child: Text("Aucun film disponible"));
          }

          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(8.0),
                child: TextField(
                  controller: _searchController,
                  decoration: InputDecoration(
                    hintText: "Rechercher un film...",
                    prefixIcon: const Icon(Icons.search),
                    suffixIcon: _query.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.clear),
                            onPressed: () => _searchController.clear(),
                          )
                        : null,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ),
              Expanded(
                child: ListView.builder(
                  itemCount: movies.length,
                  itemBuilder: (context, index) {
                    final movie = movies[index];

                    return Card(
                      margin: const EdgeInsets.all(10),
                      child: ListTile(
                        leading: ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: Image.network(
                            movie.imageUrl.isNotEmpty
                                ? movie.imageUrl
                                : 'https://via.placeholder.com/100x150',
                            width: 60,
                            height: 90,
                            fit: BoxFit.cover,
                          ),
                        ),
                        title: Text(movie.title),
                        subtitle: Text(movie.description),
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => MovieDetailsPage(movie: movie),
                            ),
                          );
                        },
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              icon: const Icon(Icons.edit, color: Colors.blue),
                              onPressed: () => _openEditDialog(context, movie),
                            ),
                            IconButton(
                              icon: const Icon(Icons.delete, color: Colors.red),
                              onPressed: () => _deleteMovie(provider, movie.id),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  void _deleteMovie(MovieProvider provider, String id) async {
    await provider.deleteMovie(id);
    ScaffoldMessenger.of(context)
        .showSnackBar(const SnackBar(content: Text("Film supprimé")));
  }

  void _openEditDialog(BuildContext context, Movie? movie) {
    final titleController =
        TextEditingController(text: movie != null ? movie.title : '');
    final descriptionController =
        TextEditingController(text: movie != null ? movie.description : '');
    final imageUrlController =
        TextEditingController(text: movie != null ? movie.imageUrl : '');

    showDialog(
      context: context,
      builder: (_) {
        return AlertDialog(
          title: Text(movie == null ? "Ajouter un Film" : "Modifier le Film"),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: titleController,
                decoration: const InputDecoration(labelText: "Titre"),
              ),
              TextField(
                controller: descriptionController,
                decoration: const InputDecoration(labelText: "Description"),
              ),
              TextField(
                controller: imageUrlController,
                decoration: const InputDecoration(labelText: "URL image"),
              ),
            ],
          ),
          actions: [
            TextButton(
              child: const Text("Annuler"),
              onPressed: () => Navigator.pop(context),
            ),
            TextButton(
              child: const Text("Enregistrer"),
              onPressed: () {
                final provider =
                    Provider.of<MovieProvider>(context, listen: false);

                final imageUrl = imageUrlController.text.isNotEmpty
                    ? imageUrlController.text
                    : 'https://via.placeholder.com/100x150';

                if (movie == null) {
                  
                  provider.addMovie(
                    titleController.text,
                    imageUrl,
                    description: descriptionController.text, 
                  );
                } else {
                  
                  provider.updateMovie(
                    Movie(
                      id: movie.id,
                      title: titleController.text,
                      description: descriptionController.text,
                      imageUrl: imageUrl,
                    ),
                  );
                }

                Navigator.pop(context);
              },
            ),
          ],
        );
      },
    );
  }
}
