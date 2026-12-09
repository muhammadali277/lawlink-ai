import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:lawlink/features/lawyers/domain/lawyer_model.dart';

class LawyerService {
  final supabase = Supabase.instance.client;

  Future<List<Lawyer>> getLawyers() async {
    final response =
        await supabase
            .from('lawyers')
            .select()
            .eq(
              'verification_status',
              'verified',
            );

    return (response as List)
        .map((e) => Lawyer.fromMap(e))
        .toList();
  }
}