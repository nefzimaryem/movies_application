import 'package:flutter/material.dart';
import '../models/movie.dart';
import '../services/api_service.dart';

class MovieProvider extends ChangeNotifier {
  final ApiService api = ApiService();

  List<Movie> movies = [];
  bool isLoading = false;


  Future<void> loadMovies() async {
    isLoading = true;
    notifyListeners();

    try {
      movies = await api.fetchMovies();
    } catch (e) {
      print("Erreur chargement films: $e");
    }

    isLoading = false;
    notifyListeners();
  }

 
  Future<void> addMovie(String title, String imageUrl, {String description = ""}) async {
    Movie? newMovie = await api.addMovie(title, imageUrl, description: description);

    if (newMovie != null) {
      movies.add(newMovie);
      notifyListeners();
    }
  }

  
  Future<void> updateMovie(Movie updatedMovie) async {
    Movie? result = await api.updateMovie(updatedMovie);

    if (result != null) {
      int index = movies.indexWhere((m) => m.id == updatedMovie.id);
      if (index != -1) {
        movies[index] = result;
        notifyListeners();
      }
    }
  }

 
  Future<void> deleteMovie(String id) async {
    bool success = await api.deleteMovie(id);

    if (success) {
      movies.removeWhere((m) => m.id == id);
      notifyListeners();
    }
  }
}
