import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/movie.dart';
import '../providers/movie_provider.dart';

class MovieDetailsPage extends StatelessWidget {
  final Movie movie;
  const MovieDetailsPage({super.key, required this.movie});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(movie.title),
        backgroundColor: Colors.deepPurple,
        actions: [
          IconButton(
            icon: const Icon(Icons.edit),
            onPressed: () => _showEditDialog(context, movie),
          ),
          IconButton(
            icon: const Icon(Icons.delete),
            onPressed: () => _confirmDelete(context, movie.id),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            movie.imageUrl.isNotEmpty
                ? Image.network(movie.imageUrl)
                : const SizedBox(height: 200),
            const SizedBox(height: 16),
            Text(
              movie.title,
              style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            Text(
              movie.description,
              style: const TextStyle(fontSize: 16),
            ),
          ],
        ),
      ),
    );
  }

  
  void _showEditDialog(BuildContext context, Movie movie) {
    final titleController = TextEditingController(text: movie.title);
    final descriptionController = TextEditingController(text: movie.description);
    final imageUrlController = TextEditingController(text: movie.imageUrl);

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Modifier le film"),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: titleController, decoration: const InputDecoration(labelText: "Titre")),
            TextField(controller: descriptionController, decoration: const InputDecoration(labelText: "Description")),
            TextField(controller: imageUrlController, decoration: const InputDecoration(labelText: "URL image")),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text("Annuler")),
          TextButton(
            onPressed: () {
              Provider.of<MovieProvider>(context, listen: false).updateMovie(
                Movie(
                  id: movie.id,
                  title: titleController.text,
                  description: descriptionController.text,
                  imageUrl: imageUrlController.text,
                ),
              );
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Film modifié")));
            },
            child: const Text("Modifier"),
          ),
        ],
      ),
    );
  }

 
  void _confirmDelete(BuildContext context, String id) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Supprimer"),
        content: const Text("Voulez-vous vraiment supprimer ce film ?"),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text("Annuler")),
          TextButton(
            onPressed: () {
              Provider.of<MovieProvider>(context, listen: false).deleteMovie(id);
              Navigator.pop(context);
              Navigator.pop(context); // revenir à la liste après suppression
              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Film supprimé")));
            },
            child: const Text("Supprimer", style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }
}
