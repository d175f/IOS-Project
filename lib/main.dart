import 'package:material_ui/material_ui.dart';

import 'app.dart';
import 'services/auth_service.dart';
import 'services/hotel_catalog_service.dart';
import 'services/json_storage_service.dart';
import 'services/product_api_service.dart';
import 'services/secure_pin_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final JsonStorageService storage = JsonStorageService();
  final AuthService authService = AuthService(storage: storage);
  final HotelCatalog catalog = await HotelCatalogService().load();

  final InitialData initialData = await loadInitialData(
    storage: storage,
    authService: authService,
    catalog: catalog,
  );

  runApp(
    TravelBookApp(
      initialData: initialData,
      storage: storage,
      authService: authService,
      productApi: ProductApiService(),
      pinService: SecurePinService(),
    ),
  );
}
