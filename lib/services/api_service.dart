import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/movie.dart';

class ApiService {
  static const String baseUrl = "http://localhost:3005"; 

 
  Future<List<Movie>> fetchMovies() async {
    final response = await http.get(Uri.parse('$baseUrl/movies'));

    if (response.statusCode == 200) {
      final List data = json.decode(response.body);
      return data.map((json) => Movie.fromJson(json)).toList();
    } else {
      throw Exception('Erreur lors du chargement des films');
    }
  }

 
  Future<Movie?> addMovie(String title, String imageUrl,
      {String description = ""}) async {
    final movie = {
      "title": title,
      "imageUrl": imageUrl,
      "description": description
    };

    final response = await http.post(
      Uri.parse('$baseUrl/movies'),
      headers: {"Content-Type": "application/json"},
      body: json.encode(movie),
    );

    if (response.statusCode == 201) {
      return Movie.fromJson(json.decode(response.body));
    } else {
      return null;
    }
  }


  Future<Movie?> updateMovie(Movie movie) async {
    final response = await http.put(
      Uri.parse('$baseUrl/movies/${movie.id}'),
      headers: {"Content-Type": "application/json"},
      body: json.encode(movie.toJson()),
    );

    if (response.statusCode == 200) {
      return Movie.fromJson(json.decode(response.body));
    } else {
      return null;
    }
  }

  Future<bool> deleteMovie(String id) async {
    final response = await http.delete(
      Uri.parse('$baseUrl/movies/$id'),
    );

    
    return response.statusCode == 200 || response.statusCode == 204;
  }
}
