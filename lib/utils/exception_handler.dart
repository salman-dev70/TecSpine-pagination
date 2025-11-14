import 'dart:async';
import 'dart:io';

class ExceptionHandler {
  static String handle(dynamic exception) {
    if (exception is SocketException) {
      // No internet / failed DNS lookup
      return "No Internet Connection. Please check your connection.";
    } else if (exception is HttpException) {
      return "Server error. Please try again later.";
    } else if (exception is FormatException) {
      return "Bad response format.";
    } else if (exception is TimeoutException) {
      return "Request timed out. Try again.";
    } else if (exception is int) {
      // HTTP status code
      switch (exception) {
        case 400:
          return "Bad Request";
        case 401:
          return "Unauthorized";
        case 403:
          return "Forbidden";
        case 404:
          return "Not Found";
        case 500:
          return "Internal Server Error";
        default:
          return "Something went wrong! (Code: $exception)";
      }
    } else {
      return "Something went wrong!";
    }
  }
}
