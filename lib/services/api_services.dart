import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:pagination/models/user_model.dart';

class ApiServices {
  static const String baseUrl = "https://dummyjson.com/users";

  // fetch users (pagination +  for search)
  Future<List<UserModel>> fetchUser({
    required int page,
    int limit = 20,
    String? query,
  }) async {
    final int skip = (page - 1) * limit;

    Uri uri;

    if (query != null && query.isNotEmpty) {
      //  Search API
      uri = Uri.parse("$baseUrl/search?q=$query&limit=$limit&skip=$skip");
    } else {
      //  Normal pagination
      uri = Uri.parse("$baseUrl?limit=$limit&skip=$skip");
    }

    final response = await http.get(uri);

    if (response.statusCode == 200) {
      final decoded = jsonDecode(response.body);

      final List<dynamic> usersJson = decoded["users"];

      return usersJson.map((e) => UserModel.fromJson(e)).toList();
    } else {
      throw Exception("Failed to load users");
    }
  }
}
