abstract class UserEvent {}

class LoadInitialUser extends UserEvent {
  final String? query; // optional search query
  LoadInitialUser({this.query});
}

class LoadNextPageUser extends UserEvent {
  final String? query; // optional search query
  LoadNextPageUser({this.query});
}

class SearchUser extends UserEvent {
  final String? query;
  SearchUser({this.query});
}
