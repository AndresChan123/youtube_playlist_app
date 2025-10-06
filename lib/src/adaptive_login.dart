import 'dart:io' show Platform;
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:googleapis_auth/googleapis_auth.dart' as auth;
import 'package:googleapis_auth/auth_io.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/link.dart';
import 'app_state.dart';

typedef _AdaptiveLoginButtonWidget = Widget Function({
  required VoidCallback? onPressed,
});

class AdaptiveLogin extends StatelessWidget {
  const AdaptiveLogin({
    super.key,
    required this.clientId,
    required this.scopes,
    required this.loginButtonChild,
  });

  final ClientId clientId;
  final List<String> scopes;
  final Widget loginButtonChild;

  @override
  Widget build(BuildContext context) {
    if (kIsWeb || Platform.isAndroid || Platform.isIOS) {
      return _GoogleSignInLogin(
        button: _loginButton,
        scopes: scopes,
      );
    } else {
      return _GoogleApisAuthLogin(
        button: _loginButton,
        scopes: scopes,
        clientId: clientId,
      );
    }
  }

  Widget _loginButton({required VoidCallback? onPressed}) => ElevatedButton(
        onPressed: onPressed,
        child: loginButtonChild,
      );
}

class _GoogleSignInLogin extends StatefulWidget {
  const _GoogleSignInLogin({
    required this.button,
    required this.scopes,
  });

  final _AdaptiveLoginButtonWidget button;
  final List<String> scopes;

  @override
  State<_GoogleSignInLogin> createState() => _GoogleSignInLoginState();
}

class _GoogleSignInLoginState extends State<_GoogleSignInLogin> {
  late final GoogleSignIn _googleSignIn = GoogleSignIn(scopes: widget.scopes);

  Future<void> _handleSignIn() async {
    try {
      final account = await _googleSignIn.signIn();
      if (account == null) {
        return; // Usuario canceló el inicio de sesión
      }

      final googleAuth = await account.authentication;
      final accessToken = googleAuth.accessToken;

      if (accessToken == null) {
        return; // No se pudo obtener el token
      }

      final credentials = auth.AccessCredentials(
        auth.AccessToken(
          'Bearer',
          accessToken,
          DateTime.now().toUtc().add(const Duration(hours: 1)),
        ),
        null, // No hay refresh token en este flujo
        widget.scopes,
      );

      if (mounted) {
        context.read<AuthedUserPlaylists>().setCredentials(credentials);
        context.go('/');
      }
    } catch (error) {
      print('Error durante el inicio de sesión: $error');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: widget.button(onPressed: _handleSignIn),
      ),
    );
  }
}

class _GoogleApisAuthLogin extends StatefulWidget {
  const _GoogleApisAuthLogin({
    required this.button,
    required this.scopes,
    required this.clientId,
  });

  final _AdaptiveLoginButtonWidget button;
  final List<String> scopes;
  final ClientId clientId;

  @override
  State<_GoogleApisAuthLogin> createState() => _GoogleApisAuthLoginState();
}

class _GoogleApisAuthLoginState extends State<_GoogleApisAuthLogin> {
  Uri? _authUrl;

  @override
  void initState() {
    super.initState();
    _initAuthFlow();
  }

  Future<void> _initAuthFlow() async {
    try {
      final authClient =
          await clientViaUserConsent(widget.clientId, widget.scopes, (url) {
        if (mounted) {
          setState(() {
            _authUrl = Uri.parse(url);
          });
        }
      }); // <--- ¡CAMBIO REVERTIDO! SE ELIMINÓ EL PARÁMETRO 'port'
      if (mounted) {
        context
            .read<AuthedUserPlaylists>()
            .setCredentials(authClient.credentials);
        context.go('/');
      }
    } catch (error) {
      print('Error en el flujo de autenticación de escritorio: $error');
    }
  }

  @override
  Widget build(BuildContext context) {
    final authUrl = _authUrl;
    if (authUrl != null) {
      return Scaffold(
        body: Center(
          child: Link(
            uri: authUrl,
            builder: (context, followLink) =>
                widget.button(onPressed: followLink),
          ),
        ),
      );
    }

    return const Scaffold(
      body: Center(
        child: CircularProgressIndicator(),
      ),
    );
  }
}
