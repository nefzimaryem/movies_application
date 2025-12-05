import 'dart:convert';
import 'package:http/http.dart' as http;

class AuthService {
  static const String baseUrl = "http://localhost:3005/users";

  
  Future<bool> signUp(String email, String password) async {
    try {
      
      final response = await http.get(Uri.parse(baseUrl));
      if (response.statusCode == 200) {
        final users = jsonDecode(response.body) as List;
        final exists = users.any((u) => u['email'] == email);
        if (exists) return false;
      }

      
      final newUser = {
        "email": email,
        "password": password
      };
      final res = await http.post(
        Uri.parse(baseUrl),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode(newUser),
      );

      return res.statusCode == 201;
    } catch (e) {
      print("Erreur signup: $e");
      return false;
    }
  }

  
  Future<bool> signIn(String email, String password) async {
    try {
      final response = await http.get(Uri.parse(baseUrl));
      if (response.statusCode == 200) {
        final users = jsonDecode(response.body) as List;
        final user = users.firstWhere(
          (u) => u['email'] == email && u['password'] == password,
          orElse: () => null,
        );
        return user != null;
      }
      return false;
    } catch (e) {
      print("Erreur signin: $e");
      return false;
    }
  }
}
