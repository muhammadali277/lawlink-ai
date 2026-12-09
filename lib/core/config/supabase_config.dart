import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:lawlink/core/config/env.dart';

class SupabaseConfig {
  const SupabaseConfig._();

  static Future<void> init() async {
    await Supabase.initialize(
      url: Env.supabaseUrl,
      // Accepts either the new `sb_publishable_...` key or the legacy anon key.
      anonKey: Env.supabasePublishableKey,
    );
  }
}
