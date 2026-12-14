import 'package:flutter/material.dart';

import 'app.dart';
import 'core/network/api_client.dart';
import 'data/repositories/auth_repository.dart';
import 'data/repositories/catalog_repository.dart';
import 'data/services/auth_service.dart';
import 'data/services/catalog_service.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();

  // Satu ApiClient dipakai seluruh service agar konfigurasi API terpusat.
  final apiClient = ApiClient();

  final authRepository = AuthRepository(
    service: AuthService(client: apiClient),
  );
  final catalogRepository = CatalogRepository(
    service: CatalogService(client: apiClient),
  );

  runApp(
    PasarUmkmApp(
      authRepository: authRepository,
      catalogRepository: catalogRepository,
    ),
  );
}
