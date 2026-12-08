import 'package:supabase_flutter/supabase_flutter.dart';

class RoleService {
  final supabase = Supabase.instance.client;

  Future<Map<String, dynamic>?> getUserData() async {
    final user = supabase.auth.currentUser;

    if (user == null) return null;

    final response = await supabase
        .from('profiles')
        .select()
        .eq('id', user.id)
        .maybeSingle();

    return response;
  }
}