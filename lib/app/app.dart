import 'dart:async';

import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../core/theme/app_theme.dart';
import 'app_session_controller.dart';
import 'router.dart';

class SharedDailiesApp extends StatefulWidget {
  const SharedDailiesApp({
    super.key,
    this.initialLocation = '/auth',
    this.sessionController,
  });

  final String initialLocation;
  final AppSessionController? sessionController;

  @override
  State<SharedDailiesApp> createState() => _SharedDailiesAppState();
}

class _SharedDailiesAppState extends State<SharedDailiesApp>
    with WidgetsBindingObserver {
  late final AppSessionController _controller;
  late final bool _ownsController;
  late final GoRouter _router;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _ownsController = widget.sessionController == null;
    _controller = widget.sessionController ?? AppSessionController();
    unawaited(_controller.loadDeviceContext());
    _router = AppRouter.createRouter(
      controller: _controller,
      initialLocation: widget.initialLocation,
    );
    unawaited(_checkLaunchAlarm());
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      unawaited(_checkLaunchAlarm());
    }
  }

  Future<void> _checkLaunchAlarm() async {
    final alarmDailyId = await _controller.consumeLaunchAlarmDailyId();
    if (alarmDailyId != null && alarmDailyId.isNotEmpty && mounted) {
      unawaited(_router.push('/alarm/$alarmDailyId'));
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _router.dispose();
    if (_ownsController) {
      _controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _controller,
      builder: (context, _) => MaterialApp.router(
        title: 'Shared Dailies',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light(),
        darkTheme: AppTheme.dark(),
        themeMode: _controller.themeMode,
        routerConfig: _router,
      ),
    );
  }
}
