import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'app.dart';
import 'core/api/api_client.dart';
import 'core/storage/auth_store.dart';
import 'core/theme/theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Token store must be ready before the first API call goes out.
  await AuthStore.init();

  // A 401 means the stored token is dead — drop it so the UI falls back to
  // the guest experience instead of retrying forever.
  ApiClient.instance.onUnauthorized = () {
    AuthStore.instance.clear();
  };

  SystemChrome.setSystemUIOverlayStyle(AppTheme.overlay);
  SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  runApp(const EcoShopApp());
}
