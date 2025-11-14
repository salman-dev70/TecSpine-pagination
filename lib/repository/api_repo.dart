import 'package:http/http.dart' as http;
import 'package:pagination/models/user_model.dart';
import 'package:pagination/services/api_services.dart';
import 'package:pagination/utils/exception_handler.dart';

class ApiRepo {
  final ApiServices apiServices;

  ApiRepo({required this.apiServices});

  // fetch User

  Future<List<UserModel>> fetchUser({required int page, String? query}) async {
    try {
      final user = apiServices.fetchUser(page: page, query: query);
      return user;
    } catch (e) {
      throw Exception(e.toString());
    }
  }
}
