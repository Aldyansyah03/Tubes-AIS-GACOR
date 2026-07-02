import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/models.dart';

const _supabaseUrl = 'https://pqbqvnqvngemfxkoqzki.supabase.co';
const _supabasePublishableKey =
    'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6InBxYnF2bnF2bmdlbWZ4a29xemtpIiwicm9sZSI6ImFub24iLCJpYXQiOjE3ODE2ODA1ODAsImV4cCI6MjA5NzI1NjU4MH0.S188SFoviuatdcMY1EMv2MCQAxtllg32xFNZWT2EsrI';

SupabaseClient get supabase => Supabase.instance.client;

Future<void> initSupabase() async {
  await Supabase.initialize(
    url: _supabaseUrl,
    publishableKey: _supabasePublishableKey,
  );
}

// ─── Profile ─────────────────────────────────────────────────────────────────
Future<Map<String, dynamic>?> fetchProfile(String phone) async {
  final res = await supabase
      .from('profiles')
      .select()
      .eq('phone_number', phone)
      .maybeSingle();
  return res;
}

Future<void> upsertProfile(Map<String, dynamic> data) async {
  await supabase.from('profiles').upsert(data, onConflict: 'phone_number');
}

// ─── Tickets ─────────────────────────────────────────────────────────────────
Future<List<Map<String, dynamic>>> fetchTickets(String phone) async {
  final res = await supabase
      .from('tickets')
      .select('*, ticket_timeline_events(*)')
      .eq('customer_phone', phone)
      .order('created_at', ascending: false);
  return List<Map<String, dynamic>>.from(res);
}

Future<void> insertTicket(Ticket ticket) async {
  await supabase.from('tickets').insert({
    'id': ticket.id,
    'ticket_number': ticket.ticketNumber,
    'customer_phone': '081234567890',
    'type': ticket.type,
    'priority': ticket.priority,
    'status': ticket.status,
    'title': ticket.title,
    'description': ticket.description,
    'assigned_to': ticket.assignedTo,
    'location_lat': ticket.location.latitude,
    'location_lng': ticket.location.longitude,
    'sla_target_hours': ticket.sla.targetResolutionTime,
    'sla_elapsed_hours': ticket.sla.elapsedTime,
    'sla_is_breached': ticket.sla.isBreached,
  });
  for (final event in ticket.timeline) {
    await supabase.from('ticket_timeline_events').insert({
      'id': event.id,
      'ticket_id': ticket.id,
      'type': event.type,
      'title': event.title,
      'description': event.description,
      'actor': event.actor,
      'created_at': event.timestamp.toIso8601String(),
    });
  }
}

Future<void> updateTicketStatus(String ticketId, String status) async {
  await supabase.from('tickets').update({
    'status': status,
    'updated_at': DateTime.now().toIso8601String(),
  }).eq('id', ticketId);
}

Future<void> addTimelineEvent(TicketTimelineEvent event, String ticketId) async {
  await supabase.from('ticket_timeline_events').insert({
    'id': event.id,
    'ticket_id': ticketId,
    'type': event.type,
    'title': event.title,
    'description': event.description,
    'actor': event.actor,
    'created_at': event.timestamp.toIso8601String(),
  });
}

// ─── Bookings ─────────────────────────────────────────────────────────────────
// ─── BTS Towers ──────────────────────────────────────────────────────────────
Future<List<Map<String, dynamic>>> fetchBtsTowers() async {
  final res = await supabase
      .from('bts_towers')
      .select()
      .order('province', ascending: true);
  return List<Map<String, dynamic>>.from(res);
}

// ─── Area Issues ──────────────────────────────────────────────────────────────
Future<List<Map<String, dynamic>>> fetchAreaIssues() async {
  final res = await supabase
      .from('area_issues')
      .select('*, issue_updates(*)')
      .order('reported_at', ascending: false);
  return List<Map<String, dynamic>>.from(res);
}

// ─── Analytics Samples ────────────────────────────────────────────────────────
Future<void> insertAnalyticsSample(AnalyticsSample sample) async {
  await supabase.from('analytics_samples').insert({
    'id': sample.id,
    'customer_phone': '081234567890',
    'source': sample.source,
    'ip_address': sample.ipAddress,
    'location_lat': sample.approximateLocation.lat,
    'location_lng': sample.approximateLocation.lng,
    'location_accuracy_meters': sample.approximateLocation.accuracyMeters,
    'location_city': sample.approximateLocation.city,
    'radio': sample.network.radio,
    'rsrp': sample.network.rsrp,
    'rsrq': sample.network.rsrq,
    'sinr': sample.network.sinr,
    'latency_ms': sample.network.latencyMs,
    'jitter_ms': sample.network.jitterMs,
    'packet_loss_pct': sample.network.packetLossPct,
    'download_mbps': sample.network.downloadMbps,
    'upload_mbps': sample.network.uploadMbps,
    'device_model': sample.device.model,
    'device_os': sample.device.os,
    'app_version': sample.device.appVersion,
    'reward_mb': sample.rewardMb,
    'rewarded': sample.rewardMb > 0,
    'sampled_at': sample.timestamp.toIso8601String(),
  });
}

Future<List<Map<String, dynamic>>> fetchAnalyticsSamples(String phone) async {
  final res = await supabase
      .from('analytics_samples')
      .select()
      .eq('customer_phone', phone)
      .order('sampled_at', ascending: false)
      .limit(50);
  return List<Map<String, dynamic>>.from(res);
}

// ─── Chat ─────────────────────────────────────────────────────────────────────
Future<void> insertChatMessage(ChatMessage msg, String phone) async {
  await supabase.from('chat_messages').insert({
    'id': msg.id,
    'customer_phone': phone,
    'role': msg.role,
    'content': msg.content,
    'suggestions': msg.suggestions ?? [],
    'sent_at': msg.timestamp.toIso8601String(),
  });
}

Future<List<Map<String, dynamic>>> fetchChatHistory(String phone) async {
  final res = await supabase
      .from('chat_messages')
      .select()
      .eq('customer_phone', phone)
      .order('sent_at', ascending: true)
      .limit(100);
  return List<Map<String, dynamic>>.from(res);
}

// ─── Mappers ──────────────────────────────────────────────────────────────────
Ticket ticketFromDb(Map<String, dynamic> row) {
  final timelines = (row['ticket_timeline_events'] as List? ?? [])
      .map((e) => TicketTimelineEvent(
            id: e['id'] as String,
            timestamp: DateTime.parse(e['created_at'] as String),
            type: e['type'] as String,
            title: e['title'] as String,
            description: e['description'] as String,
            actor: e['actor'] as String,
          ))
      .toList();

  return Ticket(
    id: row['id'] as String,
    ticketNumber: row['ticket_number'] as String,
    customerId: row['customer_phone'] as String,
    type: row['type'] as String,
    priority: row['priority'] as String,
    status: row['status'] as String,
    title: row['title'] as String,
    description: row['description'] as String,
    createdAt: DateTime.parse(row['created_at'] as String),
    updatedAt: DateTime.parse(row['updated_at'] as String),
    resolvedAt: row['resolved_at'] != null
        ? DateTime.parse(row['resolved_at'] as String)
        : null,
    sla: SLAStatus(
      targetResolutionTime: row['sla_target_hours'] as int,
      elapsedTime: (row['sla_elapsed_hours'] as num).toDouble(),
      remainingTime: ((row['sla_target_hours'] as int) -
              (row['sla_elapsed_hours'] as num).toDouble())
          .clamp(0, double.infinity),
      percentageComplete: (((row['sla_elapsed_hours'] as num) /
                  (row['sla_target_hours'] as int)) *
              100)
          .clamp(0, 100)
          .toDouble(),
      isBreached: row['sla_is_breached'] as bool,
    ),
    timeline: timelines,
    assignedTo: row['assigned_to'] as String?,
    location: Coordinates(
      latitude: (row['location_lat'] as num?)?.toDouble() ?? -6.2088,
      longitude: (row['location_lng'] as num?)?.toDouble() ?? 106.8456,
    ),
    attachments: [],
  );
}

BtsTower btsTowerFromDb(Map<String, dynamic> row) {
  return BtsTower(
    id: row['id'] as String,
    siteId: row['site_id'] as String,
    name: row['name'] as String,
    technology: row['technology'] as String,
    location: Coordinates(
      latitude: (row['location_lat'] as num).toDouble(),
      longitude: (row['location_lng'] as num).toDouble(),
    ),
    city: row['city'] as String,
    province: row['province'] as String,
    status: row['status'] as String,
    coverageRadiusM: row['coverage_radius_m'] as int,
  );
}

AreaIssue areaIssueFromDb(Map<String, dynamic> row) {
  final updates = (row['issue_updates'] as List? ?? [])
      .map((u) => IssueUpdate(
            id: u['id'] as String,
            timestamp: DateTime.parse(u['created_at'] as String),
            message: u['message'] as String,
            author: u['author'] as String,
          ))
      .toList();

  return AreaIssue(
    id: row['id'] as String,
    type: row['type'] as String,
    severity: row['severity'] as String,
    title: row['title'] as String,
    description: row['description'] as String,
    location: Coordinates(
      latitude: (row['location_lat'] as num).toDouble(),
      longitude: (row['location_lng'] as num).toDouble(),
    ),
    address: row['address'] as String,
    radius: row['radius_meters'] as int,
    affectedUsers: row['affected_users'] as int,
    reportedAt: DateTime.parse(row['reported_at'] as String),
    estimatedResolution: row['estimated_resolution'] != null
        ? DateTime.parse(row['estimated_resolution'] as String)
        : null,
    status: row['status'] as String,
    updates: updates,
  );
}
