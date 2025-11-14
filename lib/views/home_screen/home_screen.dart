import 'package:flutter/material.dart';
import 'package:bloc/bloc.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:pagination/models/user_model.dart';
import 'package:pagination/repository/api_repo.dart';
import 'package:pagination/services/api_services.dart';

import 'package:pagination/viewmodel/user_bloc.dart';
import 'package:pagination/viewmodel/user_event.dart';
import 'package:pagination/viewmodel/user_state.dart';
import 'package:pagination/views/home_screen/Error_widget.dart';

class UserScreen extends StatefulWidget {
  const UserScreen({super.key});

  @override
  State<UserScreen> createState() => _UserScreenState();
}

class _UserScreenState extends State<UserScreen> {
  late UserBloc _userBloc;
  final ScrollController _scrollController = ScrollController();
  final TextEditingController _searchController = TextEditingController();
  String? currentQuery;

  @override
  void initState() {
    super.initState();
    _userBloc = UserBloc(repository: ApiRepo(apiServices: ApiServices()));
    _userBloc.add(LoadInitialUser());

    _scrollController.addListener(() {
      if (_scrollController.position.pixels >=
          _scrollController.position.maxScrollExtent - 200) {
        final bloc = _userBloc;
        if (!bloc.isFetching && !bloc.hasReachedMax) {
          bloc.add(LoadNextPageUser());
        }
      }
    });
  }

  @override
  void dispose() {
    _userBloc.close();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: TextField(
          decoration: InputDecoration(
            hintText: "Search user",
            prefixIcon: Icon(Icons.search),
          ),
          onChanged: (value) {
            if (value.isNotEmpty) {
              _userBloc.add(SearchUser(query: value)); // live search
            } else {
              _userBloc.add(LoadInitialUser()); // clear search
            }
          },
        ),
        backgroundColor: const Color.fromARGB(255, 104, 153, 236),
        centerTitle: true,
      ),
      body: RefreshIndicator(
        onRefresh: () async => _userBloc.add(LoadInitialUser()),
        child: BlocBuilder<UserBloc, UserState>(
          bloc: _userBloc,
          builder: (context, state) {
            List<UserModel> users = [];
            bool isLoadingMore = false;

            // conditions or check states

            if (state is UserLoading) {
              return const Center(child: CircularProgressIndicator());
            } else if (state is UserLoaded) {
              users = state.users;
              isLoadingMore = false;
            } else if (state is UserPaginationLoading) {
              users = state.users;
              isLoadingMore = true;
            } else if (state is UserError) {
              return MyErrorWidget(
                error: state.message,
                onRetry: () => _userBloc.add(LoadInitialUser()),
              );
            }

            // Show data==========
            return ListView.builder(
              padding: EdgeInsets.only(left: 10, right: 10),
              controller: _scrollController,
              itemCount: users.length + (isLoadingMore ? 1 : 0),
              itemBuilder: (context, index) {
                if (index < users.length) {
                  final user = users[index];
                  return Column(
                    children: [
                      Container(
                        width: 350,

                        decoration: BoxDecoration(
                          color: const Color.fromARGB(255, 143, 183, 216),
                          borderRadius: BorderRadius.circular(20),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black,
                              offset: Offset(2, 1),
                              blurRadius: 20,
                            ),
                          ],
                        ),

                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          spacing: 10,
                          children: [
                            SizedBox(
                              height: 250,
                              width: 250,

                              // Image
                              child: FadeInImage.assetNetwork(
                                placeholder:
                                    'assets/images/placeholder.jpg', // local placeholder image
                                image: user.avatar,
                                width: 50,
                                height: 50,
                                fit: BoxFit.cover,
                                imageErrorBuilder: (
                                  context,
                                  error,
                                  stackTrace,
                                ) {
                                  return const Icon(Icons.error);
                                },
                              ),
                            ),
                            // User Name==========
                            Text(
                              user.firstname,
                              textAlign: TextAlign.center,
                              maxLines: 1,

                              style: TextStyle(fontSize: 20),
                            ),
                            // User Email========
                            Text(user.email),
                          ],
                        ),
                      ),
                      SizedBox(height: 20),
                    ],
                  );
                } else {
                  // Bottom loader
                  return const Padding(
                    padding: EdgeInsets.symmetric(vertical: 16),
                    child: Center(child: CircularProgressIndicator()),
                  );
                }
              },
            );
          },
        ),
      ),
    );
  }
}
