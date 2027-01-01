import 'dart:async';

import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:lawlink/core/supabase/realtime_changes.dart';
import 'package:lawlink/features/admin/data/admin_repository.dart';
import 'package:lawlink/features/appointments/data/appointment_repository.dart';
import 'package:lawlink/features/appointments/domain/appointment.dart';
import 'package:lawlink/features/appointments/domain/lawyer_slot.dart';
import 'package:lawlink/features/auth/data/auth_repository.dart';
import 'package:lawlink/features/auth/domain/sign_up_request.dart';
import 'package:lawlink/features/chat/data/chat_repository.dart';
import 'package:lawlink/features/chat/domain/chat_message.dart';
import 'package:lawlink/features/chat/domain/conversation_summary.dart';
import 'package:lawlink/features/lawyers/data/lawyer_repository.dart';
import 'package:lawlink/features/lawyers/domain/court.dart';
import 'package:lawlink/features/lawyers/domain/lawyer.dart';
import 'package:lawlink/features/lawyers/domain/lawyer_filters.dart';
import 'package:lawlink/features/notifications/data/notification_repository.dart';
import 'package:lawlink/features/notifications/data/notify_service.dart';
import 'package:lawlink/features/notifications/domain/app_notification.dart';

/// Never used for network calls; only satisfies repository constructors.
///
/// Token auto-refresh is off: it starts a periodic timer, which widget tests
/// report as "pending timer" when the client is first created inside a test.
final unusedSupabaseClient = SupabaseClient(
  'http://localhost:54321',
  'test-anon-key',
  authOptions: const AuthClientOptions(autoRefreshToken: false),
);

AppNotification notification(
  String id,
  DateTime createdAt, {
  bool read = false,
}) => AppNotification.fromMap({
  'id': id,
  'title': 'Title $id',
  'body': 'Body',
  'is_read': read,
  'created_at': createdAt.toUtc().toIso8601String(),
});

ChatMessage message(String id, DateTime createdAt) => ChatMessage.fromMap({
  'id': id,
  'conversation_id': 'conv',
  'sender_id': 'a',
  'receiver_id': 'b',
  'content': 'msg $id',
  'created_at': createdAt.toUtc().toIso8601String(),
});

Lawyer lawyer(String id) => Lawyer.fromMap({'id': id, 'name': 'Lawyer $id'});

// Well-formed ids for route tests (routes reject anything that isn't a UUID).
const clientId = '11111111-1111-4111-8111-111111111111';
const lawyerId = '22222222-2222-4222-8222-222222222222';
const adminId = '33333333-3333-4333-8333-333333333333';
const conversationId = '44444444-4444-4444-8444-444444444444';
const appointmentId = '55555555-5555-4555-8555-555555555555';
const unknownId = '99999999-9999-4999-8999-999999999999';

Lawyer verifiedLawyer({
  String id = lawyerId,
  String name = 'Ayesha Khan',
  String status = VerificationStatus.verified,
}) => Lawyer.fromMap({
  'id': id,
  'name': name,
  'city': 'Lahore',
  'specialty': 'Family Law',
  'fee': 5000,
  'experience_years': 8,
  'license_number': 'LHC-1234',
  'verification_status': status,
});

Court court(String id, {String province = 'Punjab', String city = 'Lahore'}) =>
    Court(
      id: id,
      province: province,
      city: city,
      courtName: 'Court $id',
      courtType: 'District',
    );

LawyerSlot slot(String id, String time, {String lawyer = lawyerId}) =>
    LawyerSlot.fromMap({
      'id': id,
      'lawyer_id': lawyer,
      'slot_date': '2030-01-01',
      'slot_time': time,
      'is_booked': false,
    });

ConversationSummary conversation({
  String id = conversationId,
  String client = clientId,
  String lawyer = lawyerId,
}) => ConversationSummary.fromMap({
  'id': id,
  'client_id': client,
  'lawyer_id': lawyer,
  'last_message_time': '2026-12-09T10:00:00Z',
  'client': {'name': 'Bilal Ahmed'},
  'lawyer': {'name': 'Ayesha Khan'},
});

/// Serves pages from an in-memory list, newest first, keyed by `before`.
class FakeNotificationRepository extends NotificationRepository {
  FakeNotificationRepository(this.all, {this.unread = 0})
    : super(unusedSupabaseClient);

  final List<AppNotification> all; // newest first
  int unread;
  final changes = StreamController<RowChange<AppNotification>>.broadcast();
  final requestedCursors = <DateTime?>[];
  int countQueries = 0;

  @override
  Future<List<AppNotification>> fetchPage(
    String userId, {
    DateTime? before,
    int limit = 20,
  }) async {
    // The real repositories send `before.toUtc()`; record the same instant.
    requestedCursors.add(before?.toUtc());
    return all
        .where((n) => before == null || n.createdAt.isBefore(before))
        .take(limit)
        .toList();
  }

  @override
  Future<int> countUnread(String userId) async {
    countQueries++;
    return unread;
  }

  @override
  Stream<RowChange<AppNotification>> watchChanges(String userId) =>
      changes.stream;

  Future<void> dispose() => changes.close();
}

class FakeLawyerRepository extends LawyerRepository {
  FakeLawyerRepository(
    this.total, {
    this.profiles = const {},
    this.courts = const [],
  }) : super(unusedSupabaseClient);

  final int total;
  final Map<String, Lawyer> profiles;
  final List<Court> courts;
  final calls = <({int offset, LawyerFilters filters})>[];
  final fetchedIds = <String>[];

  @override
  Future<Lawyer?> fetchLawyer(String id) async {
    fetchedIds.add(id);
    return profiles[id];
  }

  @override
  Future<List<Court>> fetchCourtsForLawyer(String lawyerId) async => courts;

  @override
  Future<List<Court>> fetchAllCourts() async => courts;

  @override
  Future<List<Lawyer>> fetchVerifiedLawyersPage({
    int offset = 0,
    int limit = 20,
    LawyerFilters filters = const LawyerFilters(),
  }) async {
    calls.add((offset: offset, filters: filters));
    final end = offset + limit > total ? total : offset + limit;
    return [for (var i = offset; i < end; i++) lawyer('l$i')];
  }
}

/// Holds messages oldest → newest; pages are taken from the end.
class FakeChatRepository extends ChatRepository {
  FakeChatRepository(this.all, {this.summaries = const {}})
    : super(unusedSupabaseClient, NotifyService(unusedSupabaseClient));

  final List<ChatMessage> all; // oldest → newest
  final Map<String, ConversationSummary> summaries;
  final sent = <String>[];

  @override
  Future<ConversationSummary?> fetchConversationSummary(String id) async =>
      summaries[id];

  @override
  Future<void> markConversationSeen({
    required String conversationId,
    required String myId,
  }) async {}

  @override
  Future<void> sendMessage({
    required String conversationId,
    required String senderId,
    required String receiverId,
    required String text,
  }) async => sent.add(text);
  final changes = StreamController<RowChange<ChatMessage>>.broadcast();

  Future<void> dispose() => changes.close();
  final requestedCursors = <DateTime?>[];

  @override
  Future<List<ChatMessage>> fetchMessagesPage(
    String conversationId, {
    DateTime? before,
    int limit = kMessagePageSize,
  }) async {
    // The real repositories send `before.toUtc()`; record the same instant.
    requestedCursors.add(before?.toUtc());
    final older = all
        .where((m) => before == null || m.createdAt.isBefore(before))
        .toList();
    final start = older.length > limit ? older.length - limit : 0;
    return older.sublist(start);
  }

  @override
  Stream<RowChange<ChatMessage>> watchMessageChanges(String conversationId) =>
      changes.stream;
}

/// Availability, slots and bookings in memory. Slot requests can be held
/// with [slotGate] to test out-of-order responses.
class FakeAppointmentRepository extends AppointmentRepository {
  FakeAppointmentRepository({
    this.availability = const {},
    this.slotsByDay = const {},
    this.appointments = const {},
  }) : super(unusedSupabaseClient, NotifyService(unusedSupabaseClient));

  final Map<DateTime, String> availability;
  final Map<DateTime, List<LawyerSlot>> slotsByDay;
  final Map<String, Appointment> appointments;

  /// When set, slot requests wait for it (per day).
  Map<DateTime, Completer<void>>? slotGate;
  Object? bookError;
  final bookings = <({String slotId, String meetingType, String notes})>[];

  @override
  Future<Map<DateTime, String>> fetchAvailability(String lawyerId) async =>
      availability;

  @override
  Future<List<LawyerSlot>> fetchAvailableSlots({
    required String lawyerId,
    required DateTime date,
  }) async {
    await slotGate?[date]?.future;
    return slotsByDay[date] ?? const [];
  }

  @override
  Future<Appointment?> findAppointment(String id) async => appointments[id];

  @override
  Future<void> book({
    required String slotId,
    String meetingType = 'online',
    String notes = '',
  }) async {
    if (bookError != null) throw bookError!;
    bookings.add((slotId: slotId, meetingType: meetingType, notes: notes));
  }
}

/// Records sign-ups instead of calling Supabase Auth.
class FakeAuthRepository implements AuthRepository {
  FakeAuthRepository({this.outcome = SignUpOutcome.confirmationRequired});

  SignUpOutcome outcome;
  Object? error;
  final requests = <SignUpRequest>[];

  @override
  Future<SignUpOutcome> signUp(SignUpRequest request) async {
    requests.add(request);
    if (error != null) throw error!;
    return outcome;
  }

  @override
  Stream<AuthState> authStateChanges() => const Stream.empty();

  @override
  User? get currentUser => null;

  @override
  Future<void> signIn({
    required String email,
    required String password,
  }) async {}

  @override
  Future<void> signOut() async {}
}

class FakeAdminRepository extends AdminRepository {
  FakeAdminRepository({this.lawyers = const {}}) : super(unusedSupabaseClient);

  final Map<String, Lawyer> lawyers;
  final verified = <String>[];
  final rejected = <({String id, String reason})>[];

  @override
  Future<List<Lawyer>> fetchAllLawyers() async => lawyers.values.toList();

  int lawyerFetches = 0;

  @override
  Future<Lawyer?> fetchLawyer(String lawyerId) async {
    lawyerFetches++;
    return lawyers[lawyerId];
  }

  @override
  Future<void> verifyLawyer(String lawyerId) async => verified.add(lawyerId);

  @override
  Future<void> rejectLawyer(String lawyerId, String reason) async =>
      rejected.add((id: lawyerId, reason: reason));
}

/// Lets realtime events and async state updates settle.
Future<void> pump() => Future<void>.delayed(Duration.zero);
