import 'package:flutter/material.dart';
import 'package:flex_color_scheme/flex_color_scheme.dart';
import 'package:go_router/go_router.dart';
import 'package:googleapis_auth/googleapis_auth.dart';
import 'package:provider/provider.dart';
import 'package:http/http.dart' as http;

import 'src/adaptive_login.dart'; // Importación corregida
import 'src/adaptive_playlists.dart'; // Importación corregida
import 'src/app_state.dart'; // Importación corregida
import 'src/playlist_details.dart'; // Importación corregida

void main() {
  runApp(
    ChangeNotifierProvider<AuthedUserPlaylists>(
      create: (context) => AuthedUserPlaylists(),
      child: const PlaylistsApp(),
    ),
  );
}

// TODO: Replace with your Client ID and Client Secret for Desktop configuration
final clientId = ClientId(
  'PON-TU-CLIENT-ID-AQUI.apps.googleusercontent.com', // <-- Reemplaza tu ID
  'PON-TU-CLIENT-SECRET-AQUI', // <-- Reemplaza tu Secreto
);
final scopes = [
  'https://www.googleapis.com/auth/youtube.readonly',
];

final _router = GoRouter(
  routes: <RouteBase>[
    GoRoute(
      path: '/',
      builder: (context, state) {
        return const AdaptivePlaylists();
      },
      redirect: (context, state) {
        if (!context.read<AuthedUserPlaylists>().isLoggedIn) {
          return '/login';
        } else {
          return null;
        }
      },
      routes: <RouteBase>[
        GoRoute(
          path: 'login',
          builder: (context, state) {
            return AdaptiveLogin(
              clientId: clientId,
              scopes: scopes,
              loginButtonChild: const Text('Login to YouTube'),
            );
          },
        ),
        GoRoute(
          path: 'playlist/:id',
          builder: (context, state) {
            final title = state.uri.queryParameters['title']!;
            final id = state.pathParameters['id']!;
            return Scaffold(
              appBar: AppBar(title: Text(title)),
              body: PlaylistDetails(
                playlistId: id,
                playlistName: title,
              ),
            );
          },
        ),
      ],
    ),
  ],
);

class PlaylistsApp extends StatelessWidget {
  const PlaylistsApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'Your Playlists',
      theme: FlexColorScheme.light(
        scheme: FlexScheme.red,
        useMaterial3: true,
      ).toTheme,
      darkTheme: FlexColorScheme.dark(
        scheme: FlexScheme.red,
        useMaterial3: true,
      ).toTheme,
      themeMode: ThemeMode.dark,
      debugShowCheckedModeBanner: false,
      routerConfig: _router,
    );
  }
}
