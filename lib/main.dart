import 'package:flutter/material.dart';
import 'package:pagination/repository/api_repo.dart';
import 'package:pagination/services/api_services.dart';
import 'package:pagination/viewmodel/user_bloc.dart';
import 'package:pagination/views/home_screen/home_screen.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Flutter Demo',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
      ),
      home: RepositoryProvider(
        create: (context) => ApiRepo(apiServices: ApiServices()),
        child: BlocProvider(
          create: (context) => UserBloc(repository: context.read<ApiRepo>()),
          child: const UserScreen(),
        ),
      ),
    );
  }
}
