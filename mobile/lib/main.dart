import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app.dart';
import 'core/network/site_api.dart';
import 'core/session/session_store.dart';
import 'features/site/data.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SessionStore.load();

  final Map<String, dynamic>? bootstrap = await SiteApi().fetchBootstrap();
  if (bootstrap != null) {
    SiteData.applyBootstrap(bootstrap);
  }

  runApp(const ProviderScope(child: RahtkApp()));
}
