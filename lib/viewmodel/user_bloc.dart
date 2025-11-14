import 'package:bloc/bloc.dart';
import 'package:pagination/models/user_model.dart';
import 'package:pagination/repository/api_repo.dart';
import 'package:pagination/utils/exception_handler.dart';
import 'package:pagination/viewmodel/user_event.dart';
import 'package:pagination/viewmodel/user_state.dart';

class UserBloc extends Bloc<UserEvent, UserState> {
  final ApiRepo repository;

  int page = 1;
  bool isFetching = false;
  List<UserModel> users = [];
  bool hasReachedMax = false;
  String? query;

  UserBloc({required this.repository}) : super(UserLoading()) {
    on<LoadInitialUser>(_onLoadInitial);
    on<LoadNextPageUser>(_onLoadNext);
    on<SearchUser>(_onSearchUser);
  }

  //  Initial Page Load
  Future<void> _onLoadInitial(
    LoadInitialUser event,
    Emitter<UserState> emit,
  ) async {
    page = 1;
    users.clear();
    emit(UserLoading());

    try {
      final fetchedUsers = await repository.fetchUser(
        page: page,
        query: event.query,
      );
      if (fetchedUsers.isEmpty) {
        // Agar search me koi result nahi
        emit(UserError(message: "User not found"));
      } else {
        users.addAll(fetchedUsers);
        emit(UserLoaded(users: users));
      }
    } catch (e) {
      final errorMessage = ExceptionHandler.handle(e);
      emit(UserError(message: errorMessage));
    }
  }

  //  Next Page Load (Pagination)
  Future<void> _onLoadNext(
    LoadNextPageUser event,
    Emitter<UserState> emit,
  ) async {
    if (isFetching || hasReachedMax) return; // Prevent multiple calls
    isFetching = true;

    emit(UserPaginationLoading(users: users));
    page++;

    try {
      final fetchedUsers = await repository.fetchUser(page: page);

      if (fetchedUsers.isEmpty) {
        hasReachedMax = true; // No more pages
      } else {
        users.addAll(fetchedUsers);
      }

      emit(UserLoaded(users: users));
    } catch (e) {
      final errorMessage = ExceptionHandler.handle(e);
      emit(UserError(message: errorMessage));
    } finally {
      isFetching = false;
    }
  }

  // for Search
  Future<void> _onSearchUser(SearchUser event, Emitter<UserState> emit) async {
    page = 1;
    users.clear();
    query = event.query;
    hasReachedMax = false;
    add(LoadInitialUser(query: query)); // reuse initial load logic
  }
}
