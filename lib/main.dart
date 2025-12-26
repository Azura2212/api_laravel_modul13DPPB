import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'core/app_router.dart';
import 'core/dio_client.dart';
import 'mvc/auth/bloc/auth_bloc.dart';
import 'mvc/auth/data/auth_repository.dart';
import 'mvc/auth/data/auth_storage.dart';
import 'mvc/auth/view/login_page.dart';
import 'mvc/posts/bloc/post_bloc.dart';
import 'mvc/posts/data/post_repository.dart';
import 'mvc/posts/view/post_page.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  HttpOverrides.global = CustomHttpOverrides();

  const baseUrl = 'http://10.0.2.2:8000/api'; 


  final authStorage = AuthStorage();
  final token = await authStorage.getToken();

  final dioClient = DioClient(baseUrl: baseUrl, token: token);

  final authRepository = AuthRepository(dioClient);
  final postRepository = PostRepository(dioClient);

  final appRouter = AppRouter(
    authRepository: authRepository,
    authStorage: authStorage,
    postRepository: postRepository,
  );

  runApp(MyApp(
    appRouter: appRouter,
    authRepository: authRepository,
    postRepository: postRepository,
    dioClient: dioClient, 
  ));
}

class MyApp extends StatelessWidget {
  final AppRouter appRouter;
  final AuthRepository authRepository;
  final PostRepository postRepository;
  final DioClient dioClient;

  const MyApp({
    super.key,
    required this.appRouter,
    required this.authRepository,
    required this.postRepository,
    required this.dioClient,
  });

  @override
  Widget build(BuildContext context) {
    return MultiRepositoryProvider(
      providers: [
        RepositoryProvider.value(value: authRepository),
        RepositoryProvider.value(value: postRepository),
      ],
      child: MultiBlocProvider(
        providers: [
          BlocProvider(
            create: (_) => AuthBloc(
              authRepository: authRepository,
              authStorage: AuthStorage(),
            )..add(const AuthCheckRequested()),
          ),
        ],
        child: Builder(
          builder: (context) {
            return BlocListener<AuthBloc, AuthState>(
              listener: (context, state) {
                if (state.status == AuthStatus.authenticated) {
                  AuthStorage().getToken().then((token) {
                    if (token != null) dioClient.updateToken(token);
                  });
                } else if (state.status == AuthStatus.unauthenticated) {
                  dioClient.clearToken();
                }
              },
              child: MaterialApp(
                title: 'Flutter Laravel API',
                theme: ThemeData(
                  colorScheme: ColorScheme.fromSeed(seedColor: Colors.indigo),
                  useMaterial3: true,
                ),
                debugShowCheckedModeBanner: false,
                onGenerateRoute: appRouter.onGenerateRoute,
                home: BlocBuilder<AuthBloc, AuthState>(
                  builder: (context, state) {
                    if (state.status == AuthStatus.loading) {
                      return const Scaffold(body: Center(child: CircularProgressIndicator()));
                    } else if (state.status == AuthStatus.authenticated) {
                      return BlocProvider(
                        create: (_) => PostBloc(postRepository)..add(const PostFetched()),
                        child: const PostPage(),
                      );
                    } else {
                      return const LoginPage();
                    }
                  },
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class CustomHttpOverrides extends HttpOverrides {
  @override
  HttpClient createHttpClient(SecurityContext? context) {
    return super.createHttpClient(context)
      ..badCertificateCallback = (X509Certificate cert, String host, int port) => true;
  }
}