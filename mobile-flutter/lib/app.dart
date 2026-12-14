import 'package:flutter/material.dart';

import 'core/config/app_constants.dart';
import 'data/repositories/auth_repository.dart';
import 'data/repositories/catalog_repository.dart';
import 'providers/auth_controller.dart';
import 'screens/auth/login_screen.dart';
import 'screens/main_shell.dart';
import 'screens/splash_screen.dart';
import 'theme/app_theme.dart';

class PasarUmkmApp extends StatefulWidget {
  const PasarUmkmApp({
    super.key,
    required this.authRepository,
    required this.catalogRepository,
  });

  final AuthRepository authRepository;
  final CatalogRepository catalogRepository;

  @override
  State<PasarUmkmApp> createState() => _PasarUmkmAppState();
}

class _PasarUmkmAppState extends State<PasarUmkmApp> {
  late final AuthController _authController = AuthController(
    repository: widget.authRepository,
  );

  @override
  void initState() {
    super.initState();
    _authController.bootstrap();
  }

  @override
  void dispose() {
    _authController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: AppConstants.appName,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      home: _AuthGate(
        authController: _authController,
        catalogRepository: widget.catalogRepository,
      ),
    );
  }
}

class _AuthGate extends StatelessWidget {
  const _AuthGate({
    required this.authController,
    required this.catalogRepository,
  });

  final AuthController authController;
  final CatalogRepository catalogRepository;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: authController,
      builder: (context, _) {
        return switch (authController.status) {
          AuthStatus.initializing => const SplashScreen(),
          AuthStatus.signedOut => LoginScreen(authController: authController),
          AuthStatus.guest || AuthStatus.authenticated => MainShell(
              key: ValueKey<String>(
                '${authController.status.name}-'
                '${authController.session?.user.id ?? 'guest'}',
              ),
              authController: authController,
              catalogRepository: catalogRepository,
            ),
        };
      },
    );
  }
}
