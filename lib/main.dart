import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'app/app.dart';
import 'app/app_session_controller.dart';
import 'app/local_session_store.dart';
import 'core/config/app_config.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  if (AppConfig.isSupabaseConfigured) {
    await Supabase.initialize(
      url: AppConfig.supabaseUrl,
      publishableKey: AppConfig.supabaseAnonKey,
    );
  }

  final controller = AppSessionController(store: FileLocalSessionStore());
  await controller.hydrate();

  runApp(
    ProviderScope(
      child: SharedDailiesApp(
        sessionController: controller,
        initialLocation:
            controller.onboardingCompleted ? '/dashboard' : '/auth',
      ),
    ),
  );
}
