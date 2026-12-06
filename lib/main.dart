import 'package:flutter/widgets.dart';
import 'package:intl/date_symbol_data_local.dart';

import 'app/koneksi_app.dart';
import 'app/progress/app_state.dart';
import 'app/progress/app_view.dart' show ConfigMissing;
import 'core/config/app_config.dart';
import 'core/figma/design_node.dart';
import 'core/services/progress_repository.dart';
import 'core/services/supabase_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting('id_ID');
  if (!AppConfig.demo && !AppConfig.configured) {
    runApp(const ConfigMissing());
    return;
  }
  if (!AppConfig.demo) {
    await SupabaseService.initialize(
      url: AppConfig.url,
      anonKey: AppConfig.key,
    );
  }
  final catalog = await DesignCatalog.load();
  final repository = await KoneksiRepository.create();
  runApp(KoneksiApp(state: AppState(repository, catalog)));
}
