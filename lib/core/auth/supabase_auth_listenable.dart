import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:upflow_1/core/auth/app_auth_cache.dart';
import 'package:upflow_1/supabase/supabase_config.dart';

class SupabaseAuthListenable extends ChangeNotifier {
  SupabaseAuthListenable() {
    _sub = SupabaseConfig.auth.onAuthStateChange.listen((_) {
      AppAuthCache.invalidate();
      notifyListeners();
    });
  }

  StreamSubscription<AuthState>? _sub;

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }
}
