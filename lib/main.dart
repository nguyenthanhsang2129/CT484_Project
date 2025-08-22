import 'package:ct484_project/providers/auth_provider.dart';
import 'package:ct484_project/screens/home_screen.dart';
import 'package:ct484_project/screens/login_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:provider/provider.dart';

import 'providers/category_provider.dart';
import 'providers/chapter_provider.dart';
import 'providers/follow_provider.dart';
import 'providers/story_provider.dart';
import 'providers/theme_provider.dart';
import 'providers/user_provider.dart';

Future<void> main() async {
  await dotenv.load();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (ctx) => ThemeProvider()),
        ChangeNotifierProvider(create: (ctx) => UserProvider()),
        ChangeNotifierProvider(create: (ctx) => StoryProvider()),
        ChangeNotifierProvider(create: (ctx) => FollowProvider()),
        ChangeNotifierProvider(create: (ctx) => ChapterProvider()),
        ChangeNotifierProvider(create: (ctx) => AuthProvider()),
        ChangeNotifierProvider(create: (ctx) => CategoryProvider()),
      ],
      child: Consumer<ThemeProvider>(
        builder: (context, themeProvider, child) {
          return MaterialApp(
            debugShowCheckedModeBanner: false,
            theme: ThemeProvider.lightTheme,
            darkTheme: ThemeProvider.darkTheme,
            themeMode: themeProvider.currentTheme,
            home: Consumer<AuthProvider>(
              builder: (ctx, authProvider, _) {
                return authProvider.isAuth
                    ? const SafeArea(child: HomeScreen())
                    : FutureBuilder(
                        future: authProvider.tryAutoLogin(),
                        builder: (ctx, snapshot) {
                          return snapshot.connectionState ==
                                  ConnectionState.waiting
                              ? const SafeArea(
                                  child: Center(
                                      child: CircularProgressIndicator()))
                              : const SafeArea(child: LoginPage());
                        },
                      );
              },
            ),
          );
        },
      ),
    );
  }
}
