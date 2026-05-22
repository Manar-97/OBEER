import 'dart:async';
import 'package:app_links/app_links.dart';
import 'package:flutter/material.dart';

class DeepLinkService {
  final GlobalKey<NavigatorState> navigatorKey;
  StreamSubscription? _sub;

  DeepLinkService(this.navigatorKey);

  Future<void> init() async {
    final appLinks = AppLinks();

    try {
      final initialUri = await appLinks.getInitialLink();
      if (initialUri != null) {
        _handleUri(initialUri);
      }
    } catch (e) {
      debugPrint("Initial deep link error: $e");
    }

    _sub = appLinks.uriLinkStream.listen(_handleUri);
  }

  void _handleUri(Uri uri) {
    debugPrint("📩 DEEP LINK: $uri");

    if (uri.host == "reset-callback") {
      navigatorKey.currentState?.pushNamed("/reset-password");
      return;
    }

    if (uri.host == "login-callback") {
      // ❌ DO NOTHING HERE
      // Supabase already handles session automatically
      debugPrint("OAuth callback received - handled by Supabase");
      return;
    }

    debugPrint("⚠️ UNKNOWN DEEP LINK");
  }

  void dispose() => _sub?.cancel();
}
