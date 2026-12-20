import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

import '../core/theme/app_theme.dart';
import 'router.dart';

class SharedDailiesApp extends StatefulWidget {
  const SharedDailiesApp({super.key, this.initialLocation = '/auth'});

  final String initialLocation;

  @override
  State<SharedDailiesApp> createState() => _SharedDailiesAppState();
}

class _SharedDailiesAppState extends State<SharedDailiesApp> {
  late final GoRouter _router;

  @override
  void initState() {
    super.initState();
    _router = AppRouter.createRouter(initialLocation: widget.initialLocation);
  }

  @override
  void dispose() {
    _router.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'Shared Dailies',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      routerConfig: _router,
    );
  }
}
