import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import 'app.dart';
import 'data/services/supabase_service.dart';
import 'state/app_state.dart';
import 'state/mushaf_state.dart';
import 'state/player_controller.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.dark,
      systemNavigationBarColor: Colors.transparent,
    ),
  );

  await SupabaseService.instance.init();

  final appState = AppState();
  await appState.load();

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider<AppState>.value(value: appState),
        ChangeNotifierProvider<MushafState>(create: (_) => MushafState()),
        ChangeNotifierProvider<PlayerController>(create: (_) => PlayerController()),
      ],
      child: const MutqinApp(),
    ),
  );
}
