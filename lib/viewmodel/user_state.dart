import 'package:pagination/models/user_model.dart';

sealed class UserState {}

class UserLoading extends UserState {}

class UserLoaded extends UserState {
  final List<UserModel> users;
  UserLoaded({required this.users});
}

class UserPaginationLoading extends UserState {
  final List<UserModel> users;
  UserPaginationLoading({required this.users});
}

class UserError extends UserState {
  final String message;
  UserError({required this.message});
}
