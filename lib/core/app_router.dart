import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../mvc/auth/bloc/auth_bloc.dart';
import '../mvc/auth/data/auth_repository.dart';
import '../mvc/auth/data/auth_storage.dart';
import '../mvc/auth/view/login_page.dart';
import '../mvc/auth/view/register_page.dart';
import '../mvc/posts/bloc/post_bloc.dart';
import '../mvc/posts/data/post_repository.dart';
import '../mvc/posts/view/post_page.dart';
import '../mvc/posts/view/post_form_page.dart';

class AppRouter {
  final AuthRepository authRepository;
  final AuthStorage authStorage;
  final PostRepository postRepository;

  AppRouter({
    required this.authRepository,
    required this.authStorage,
    required this.postRepository,
  });

  Route<dynamic>? onGenerateRoute(RouteSettings settings) {
    switch (settings.name) {
      // Route Utama: Cek Login/Logout diatur oleh AuthBloc di main.dart
      case '/': 
        return MaterialPageRoute(
          builder: (_) => const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          ),
        );

      case LoginPage.routeName:
        return MaterialPageRoute(
          builder: (_) => BlocProvider(
            create: (_) => AuthBloc(
              authRepository: authRepository,
              authStorage: authStorage,
            ),
            child: const LoginPage(),
          ),
        );

      case RegisterPage.routeName:
        return MaterialPageRoute(
          builder: (_) => BlocProvider(
            create: (_) => AuthBloc(
              authRepository: authRepository,
              authStorage: authStorage,
            ),
            child: const RegisterPage(),
          ),
        );

      case PostPage.routeName:
        return MaterialPageRoute(
          builder: (_) => BlocProvider(
            create: (_) => PostBloc(postRepository)..add(const PostFetched()),
            child: const PostPage(),
          ),
        );

      case PostFormPage.routeName:
        return MaterialPageRoute(
          builder: (_) => BlocProvider(
            create: (_) => PostBloc(postRepository),
            child: const PostFormPage(),
          ),
        );

      default:
        return null;
    }
  }
}