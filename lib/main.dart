import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app.dart';
import 'data/repositories/session_repository.dart';
import 'data/services/local_cache_service.dart';
import 'data/services/session_storage.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final SharedPreferences prefs = await SharedPreferences.getInstance();
  final LocalCacheService cacheService = LocalCacheService(prefs);
  final SessionRepository sessionRepository = SessionRepository(
    storage: SecureSessionStorage(),
  );
  await sessionRepository.restore();

  runApp(
    ElasPorElasApp(
      sessionRepository: sessionRepository,
      cacheService: cacheService,
    ),
  );
}
