import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:lawlink/features/admin/data/admin_repository.dart';
import 'package:lawlink/features/lawyers/domain/lawyer.dart';

/// All lawyers, newest signup first (admin verification panel).
final adminLawyersProvider = FutureProvider<List<Lawyer>>(
  (ref) => ref.watch(adminRepositoryProvider).fetchAllLawyers(),
);
