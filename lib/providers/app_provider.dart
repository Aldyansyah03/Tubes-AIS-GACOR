import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/foundation.dart';
import '../models/models.dart';
import '../data/mock_data.dart';
import '../services/supabase_service.dart';

/// Reward configuration — single source of truth for the auto-scan program.
class RewardPolicy {
  /// MB granted per valid auto background scan.
  static const int mbPerAutoScan = 25;

  /// MB granted per manual speed test (kept for the diagnostic screen).
  static const int mbPerManualScan = 75;

  /// Hard ceiling on bonus data per calendar month — prevents abuse.
  static const int monthlyCapMb = 8 * 1024; // 8 GB

  /// Interval between automatic background scans.
  static const Duration scanInterval = Duration(minutes: 30);
}

class AppProvider extends ChangeNotifier {
  // Auth state
  AuthUser? _user;
  bool _isAuthenticated = false;

  // Consent — ALL required for this analytics-first program.
  bool _consentAccepted = false;

  // Reward wallet + monthly accumulator
  RewardWallet _rewardWallet = const RewardWallet(
    balanceMb: 150,
    lifetimeEarnedMb: 450,
    streakDays: 5,
  );
  int _monthEarnedMb = 0; // resets each calendar month
  int _monthYearKey = 0; // YYYYMM, used to detect month rollover

  // Analytics samples (most recent first)
  final List<AnalyticsSample> _analyticsSamples = [];

  // Data
  List<Ticket> _tickets = [];
  List<ChatMessage> _chatMessages = [];
  List<AreaIssue> _areaIssues = [];

  // Background auto-scan
  Timer? _autoScanTimer;
  bool _autoScanRunning = false;
  DateTime? _lastScanAt;

  // Loading flags
  bool _loadingTickets = false;

  // Pending phone for OTP flow
  String _pendingPhone = '081234567890';
  String? _latestOtp;

  // ─── Getters ───────────────────────────────────────────────────────────────
  AuthUser? get user => _user;
  bool get isAuthenticated => _isAuthenticated;
  bool get consentAccepted => _consentAccepted;
  String? get latestOtp => _latestOtp;
  RewardWallet get rewardWallet => _rewardWallet;
  int get monthEarnedMb => _monthEarnedMb;
  int get monthlyCapMb => RewardPolicy.monthlyCapMb;
  bool get monthlyCapReached => _monthEarnedMb >= RewardPolicy.monthlyCapMb;
  double get monthlyProgress =>
      (_monthEarnedMb / RewardPolicy.monthlyCapMb).clamp(0.0, 1.0);

  List<AnalyticsSample> get analyticsSamples =>
      List.unmodifiable(_analyticsSamples);
  List<Ticket> get tickets => _tickets;
  List<ChatMessage> get chatMessages => _chatMessages;
  List<AreaIssue> get areaIssues => _areaIssues;
  bool get loadingTickets => _loadingTickets;
  bool get autoScanRunning => _autoScanRunning;
  DateTime? get lastScanAt => _lastScanAt;

  Ticket? get activeTicket {
    final active = _tickets.where((t) => t.isActive).toList();
    return active.isNotEmpty ? active.first : null;
  }

  int get activeTicketCount => _tickets.where((t) => t.isActive).length;

  /// Most recent network health derived from the latest analytics sample, or
  /// the fallback mock when no sample exists yet.
  NetworkHealth get latestNetworkHealth {
    if (_analyticsSamples.isEmpty) return mockNetworkHealth;
    return _networkHealthFromSample(_analyticsSamples.first);
  }

  // ─── Internal helpers ──────────────────────────────────────────────────────
  /// Builds a [NetworkHealth] snapshot from a single [AnalyticsSample].
  /// All thresholds are explicit so the mapping stays deterministic and
  /// reviewable.
  NetworkHealth _networkHealthFromSample(AnalyticsSample sample) {
    final net = sample.network;
    final rsrp = net.rsrp;
    final latencyMs = net.latencyMs;
    final packetLossPct = net.packetLossPct;
    final downloadMbps = net.downloadMbps;

    // Bars: 0..5 by RSRP bands.
    int bars;
    if (rsrp >= -60) {
      bars = 5;
    } else if (rsrp >= -70) {
      bars = 4;
    } else if (rsrp >= -80) {
      bars = 3;
    } else if (rsrp >= -95) {
      bars = 2;
    } else if (rsrp >= -110) {
      bars = 1;
    } else {
      bars = 0;
    }

    // Signal quality label.
    String signalQuality;
    if (rsrp >= -65) {
      signalQuality = 'excellent';
    } else if (rsrp >= -80) {
      signalQuality = 'good';
    } else if (rsrp >= -95) {
      signalQuality = 'fair';
    } else if (rsrp >= -110) {
      signalQuality = 'poor';
    } else {
      signalQuality = 'critical';
    }

    // Latency status.
    String latencyStatus;
    if (latencyMs < 50) {
      latencyStatus = 'excellent';
    } else if (latencyMs < 80) {
      latencyStatus = 'good';
    } else if (latencyMs < 120) {
      latencyStatus = 'fair';
    } else if (latencyMs < 200) {
      latencyStatus = 'poor';
    } else {
      latencyStatus = 'critical';
    }

    // Packet loss status.
    String packetLossStatus;
    if (packetLossPct < 0.5) {
      packetLossStatus = 'excellent';
    } else if (packetLossPct < 1.0) {
      packetLossStatus = 'good';
    } else if (packetLossPct < 2.0) {
      packetLossStatus = 'fair';
    } else if (packetLossPct < 4.0) {
      packetLossStatus = 'poor';
    } else {
      packetLossStatus = 'critical';
    }

    // Bandwidth status (driven by download speed).
    String bandwidthStatus;
    if (downloadMbps < 10) {
      bandwidthStatus = 'poor';
    } else if (downloadMbps < 25) {
      bandwidthStatus = 'fair';
    } else if (downloadMbps < 60) {
      bandwidthStatus = 'good';
    } else {
      bandwidthStatus = 'excellent';
    }

    // Overall = worst of the four sub-statuses.
    // Priority: critical > poor > fair > good > excellent.
    const statusPriority = ['excellent', 'good', 'fair', 'poor', 'critical'];
    final candidates = <String>[
      signalQuality,
      latencyStatus,
      packetLossStatus,
      bandwidthStatus,
    ];
    final worst = candidates.reduce((a, b) =>
        statusPriority.indexOf(a) > statusPriority.indexOf(b) ? a : b);

    // Min latency is bounded below by 0; total packets used for loss calc.
    final minLatency = latencyMs - 5 < 0 ? 0 : latencyMs - 5;
    final packetsLost = (packetLossPct / 100 * 1000).round();

    return NetworkHealth(
      overall: worst,
      signalStrength: SignalStrength(
        value: rsrp,
        bars: bars,
        quality: signalQuality,
        technology: net.radio,
      ),
      latency: LatencyMetrics(
        current: latencyMs,
        average: latencyMs,
        min: minLatency,
        max: latencyMs + 10,
        status: latencyStatus,
      ),
      packetLoss: PacketLossMetrics(
        percentage: packetLossPct,
        packetsLost: packetsLost,
        packetsTotal: 1000,
        status: packetLossStatus,
      ),
      bandwidth: BandwidthMetrics(
        download: downloadMbps,
        upload: net.uploadMbps,
        status: bandwidthStatus,
      ),
      lastUpdated: sample.timestamp,
    );
  }

  /// Great-circle distance in meters between two lat/lng pairs using the
  /// standard Haversine formula. Earth radius is approximated as 6371000 m.
  /// Used by [_runAutoScan] to test whether the user's location falls
  /// inside an active area-issue radius.
  static double _haversineDistanceMeters(
    double lat1,
    double lng1,
    double lat2,
    double lng2,
  ) {
    const earthRadiusM = 6371000.0;
    final dLat = (lat2 - lat1) * math.pi / 180.0;
    final dLng = (lng2 - lng1) * math.pi / 180.0;
    final lat1Rad = lat1 * math.pi / 180.0;
    final lat2Rad = lat2 * math.pi / 180.0;
    final sinDLat = math.sin(dLat / 2);
    final sinDLng = math.sin(dLng / 2);
    final a = sinDLat * sinDLat +
        math.cos(lat1Rad) * math.cos(lat2Rad) * sinDLng * sinDLng;
    final c = 2 * math.atan2(math.sqrt(a), math.sqrt(1 - a));
    return earthRadiusM * c;
  }

  // ─── Consent ───────────────────────────────────────────────────────────────
  /// Single master consent — accepting it covers all data categories the
  /// analytics program needs (IP, location, signal, device, background tests).
  void acceptConsent() {
    _consentAccepted = true;
    notifyListeners();
  }

  void revokeConsent() {
    _consentAccepted = false;
    notifyListeners();
  }

  // ─── Auth ──────────────────────────────────────────────────────────────────
  Map<String, dynamic> requestOtp(String phone) {
    _pendingPhone = phone.trim();
    const otp = '123456';
    _latestOtp = otp;
    notifyListeners();
    return {'ok': true, 'message': 'OTP dikirim ke $_pendingPhone', 'devOtp': otp};
  }

  Future<Map<String, dynamic>> verifyOtp(String otp) async {
    if (!_consentAccepted) {
      return {
        'ok': false,
        'message': 'Setujui program analitik & reward terlebih dahulu.'
      };
    }
    if (otp != _latestOtp && otp != '123456') {
      return {'ok': false, 'message': 'OTP salah, silakan coba lagi.'};
    }

    final phone = _pendingPhone;
    final msisdn = phone.startsWith('0') ? '62${phone.substring(1)}' : phone;
    final name = _deriveName(phone);

    try {
      await upsertProfile({
        'phone_number': phone,
        'name': name,
        'plan_name': 'LOOP 50GB 5G',
        'city': 'Jakarta Selatan',
        'consent_accepted': true,
        'updated_at': DateTime.now().toIso8601String(),
      });
    } catch (e) {
      debugPrint('Profile upsert error: $e');
    }

    _user = AuthUser(
      id: 'CUST-$phone',
      name: name,
      phoneNumber: phone,
      msisdn: msisdn,
      planName: 'LOOP 50GB 5G',
      city: 'Jakarta Selatan',
      joinedAt: DateTime(2023, 1, 15).toIso8601String().split('T').first,
    );
    _isAuthenticated = true;
    _ensureMonthKey();
    notifyListeners();

    await _loadAllData(phone);
    _startAutoScan();
    return {'ok': true, 'message': 'Login berhasil!'};
  }

  /// Demo-only deterministic display name so the UI reads naturally without
  /// a backend. Replace with real profile lookup when wired to Telkomsel auth.
  String _deriveName(String phone) {
    if (phone == '081234567890') return 'Budi Santoso';
    final seed = phone.hashCode.abs();
    const first = ['Andi', 'Siti', 'Rudi', 'Dewi', 'Joko', 'Rina', 'Bayu', 'Maya'];
    const last = ['Wijaya', 'Pratama', 'Saputra', 'Lestari', 'Hidayat', 'Anggraini'];
    return '${first[seed % first.length]} ${last[(seed ~/ 7) % last.length]}';
  }

  // ─── Data loading ──────────────────────────────────────────────────────────
  Future<void> _loadAllData([String? phone]) async {
    final p = phone ?? _pendingPhone;
    await Future.wait([
      _loadTickets(p),
      _loadAreaIssues(),
      _loadChatHistory(p),
    ]);
  }

  Future<void> _loadTickets(String phone) async {
    _loadingTickets = true;
    notifyListeners();
    try {
      final rows = await fetchTickets(phone);
      _tickets = rows.map(ticketFromDb).toList();
      if (_tickets.isEmpty) _tickets = List.from(mockTickets);
    } catch (e) {
      debugPrint('Load tickets error: $e');
      _tickets = List.from(mockTickets);
    }
    _loadingTickets = false;
    notifyListeners();
  }

  Future<void> _loadAreaIssues() async {
    try {
      final rows = await fetchAreaIssues();
      _areaIssues = rows.map(areaIssueFromDb).toList();
      if (_areaIssues.isEmpty) _areaIssues = List.from(mockAreaIssues);
    } catch (e) {
      debugPrint('Load area issues error: $e');
      _areaIssues = List.from(mockAreaIssues);
    }
    notifyListeners();
  }

  Future<void> _loadChatHistory(String phone) async {
    try {
      final rows = await fetchChatHistory(phone);
      if (rows.isNotEmpty) {
        _chatMessages = rows
            .map((r) => ChatMessage(
                  id: r['id'] as String,
                  role: r['role'] as String,
                  content: r['content'] as String,
                  timestamp: DateTime.parse(r['sent_at'] as String),
                  suggestions: (r['suggestions'] as List?)?.cast<String>(),
                ))
            .toList();
      } else {
        _chatMessages = List.from(mockChatMessages);
      }
    } catch (e) {
      debugPrint('Load chat history error: $e');
      _chatMessages = List.from(mockChatMessages);
    }
    notifyListeners();
  }

  // ─── Reward engine: auto background scan ───────────────────────────────────
  /// Ensures the monthly accumulator is bound to the current calendar month.
  /// When the month rolls over, the counter resets so the user can earn again.
  void _ensureMonthKey() {
    final now = DateTime.now();
    final key = now.year * 100 + now.month;
    if (_monthYearKey != key) {
      _monthYearKey = key;
      _monthEarnedMb = 0;
    }
  }

  void _startAutoScan() {
    _autoScanTimer?.cancel();
    // Seed a first scan shortly after login so the user sees immediate value.
    _autoScanTimer = Timer(RewardPolicy.scanInterval, _runAutoScan);
  }

  Future<void> _runAutoScan() async {
    if (!_isAuthenticated || _autoScanRunning) return;
    _autoScanRunning = true;
    notifyListeners();

    await Future.delayed(const Duration(milliseconds: 1200));
    _ensureMonthKey();

    final rewarded = !monthlyCapReached;
    final mb = rewarded ? RewardPolicy.mbPerAutoScan : 0;

    final sample = _buildSample('background_ping', mb, rewarded);
    _analyticsSamples.insert(0, sample);
    _lastScanAt = DateTime.now();

    if (rewarded) {
      _rewardWallet = _rewardWallet.copyWith(
        balanceMb: _rewardWallet.balanceMb + mb,
        lifetimeEarnedMb: _rewardWallet.lifetimeEarnedMb + mb,
        lastRewardAt: DateTime.now().toIso8601String(),
      );
      _monthEarnedMb += mb;
    }

    notifyListeners();

    // Auto-ticket generation (Issue 6): trigger a signal ticket when quality
    // is poor, and an outage ticket when the user's location falls inside any
    // active area-issue radius.
    await maybeCreateSignalTicket(
      rsrp: sample.network.rsrp,
      latency: sample.network.latencyMs.toDouble(),
    );

    // Check if the user location falls inside any active area outage.
    for (final issue in _areaIssues) {
      if (issue.status == 'resolved') continue;
      final distanceM = _haversineDistanceMeters(
        sample.approximateLocation.lat,
        sample.approximateLocation.lng,
        issue.location.latitude,
        issue.location.longitude,
      );
      if (distanceM <= issue.radius) {
        await maybeCreateOutageTicket(issue);
      }
    }

    try {
      await insertAnalyticsSample(sample);
      await upsertProfile({
        'phone_number': _pendingPhone,
        'reward_balance_mb': _rewardWallet.balanceMb,
        'lifetime_earned_mb': _rewardWallet.lifetimeEarnedMb,
        'updated_at': DateTime.now().toIso8601String(),
      });
    } catch (e) {
      debugPrint('Auto-scan persist error: $e');
    }

    _autoScanRunning = false;
    notifyListeners();
    _autoScanTimer = Timer(RewardPolicy.scanInterval, _runAutoScan);
  }

  AnalyticsSample _buildSample(String source, int rewardMb, bool rewarded) {
    final n = _analyticsSamples.length;
    return AnalyticsSample(
      id: 'SAMPLE-${DateTime.now().millisecondsSinceEpoch}',
      timestamp: DateTime.now(),
      source: source,
      ipAddress: '112.215.${n + 1}.${n + 10}',
      approximateLocation: const SampleLocation(
        lat: -6.2088,
        lng: 106.8456,
        accuracyMeters: 150,
        city: 'Jakarta Selatan',
      ),
      network: SampleNetwork(
        radio: n.isEven ? '5G' : '4G',
        rsrp: -75 - (n % 8),
        rsrq: -10 - (n % 4),
        sinr: 15 - (n % 5),
        latencyMs: 40 + (n % 12),
        jitterMs: 4 + (n % 3),
        packetLossPct: 0.6 + (n % 3) * 0.2,
        downloadMbps: 80.0 + (n * 1.8),
        uploadMbps: 40.0 + (n * 0.9),
      ),
      device: const SampleDevice(
        model: 'Samsung Galaxy S23',
        os: 'Android 14',
        appVersion: '1.0.0',
      ),
      rewardMb: rewarded ? rewardMb : 0,
    );
  }

  /// Manual speed test from the diagnostic screen — still rewarded, still
  /// subject to the same monthly cap.
  Future<void> runNetworkScan(String source) async {
    if (!_isAuthenticated) return;
    _ensureMonthKey();
    final rewarded = !monthlyCapReached;
    final mb = rewarded ? RewardPolicy.mbPerManualScan : 0;
    final sample = _buildSample(source, mb, rewarded);

    _analyticsSamples.insert(0, sample);
    _lastScanAt = DateTime.now();

    if (rewarded) {
      _rewardWallet = _rewardWallet.copyWith(
        balanceMb: _rewardWallet.balanceMb + mb,
        lifetimeEarnedMb: _rewardWallet.lifetimeEarnedMb + mb,
        lastRewardAt: DateTime.now().toIso8601String(),
      );
      _monthEarnedMb += mb;
    }
    notifyListeners();

    try {
      await insertAnalyticsSample(sample);
      await upsertProfile({
        'phone_number': _pendingPhone,
        'reward_balance_mb': _rewardWallet.balanceMb,
        'lifetime_earned_mb': _rewardWallet.lifetimeEarnedMb,
        'updated_at': DateTime.now().toIso8601String(),
      });
    } catch (e) {
      debugPrint('Save scan error: $e');
    }
  }

  // ─── Auto-tickets (system-generated) ───────────────────────────────────────
  /// Generates a ticket automatically. Triggered by (a) persistent poor signal
  /// detected by the scan engine, or (b) the user's location intersecting an
  /// active area outage. The customer never files a ticket manually.
  Future<Ticket> _createSystemTicket({
    required String reason,
    required String description,
    required Coordinates location,
    String type = 'signal_issue',
    String priority = 'high',
  }) async {
    final now = DateTime.now();
    final seq = (now.millisecondsSinceEpoch % 100000).toString().padLeft(5, '0');
    final ticket = Ticket(
      id: 'TKT-SYS-${now.millisecondsSinceEpoch}',
      ticketNumber:
          'TKT-${now.year}${now.month.toString().padLeft(2, '0')}${now.day.toString().padLeft(2, '0')}-$seq',
      customerId: _pendingPhone,
      type: type,
      priority: priority,
      status: 'open',
      title: reason,
      description: description,
      createdAt: now,
      updatedAt: now,
      sla: SLAStatus(
        targetResolutionTime: 24,
        elapsedTime: 0,
        remainingTime: 24,
        percentageComplete: 0,
        isBreached: false,
      ),
      timeline: [
        TicketTimelineEvent(
          id: 'TL-SYS-${now.millisecondsSinceEpoch}',
          timestamp: now,
          type: 'created',
          title: 'Tiket Dibuat Otomatis',
          description: description,
          actor: 'system',
        ),
      ],
      location: location,
      attachments: [],
    );
    _tickets.insert(0, ticket);
    notifyListeners();

    try {
      await insertTicket(ticket);
    } catch (e) {
      debugPrint('Auto-ticket insert error: $e');
    }
    return ticket;
  }

  /// Called by the auto-scan engine when quality drops below threshold.
  Future<void> maybeCreateSignalTicket({required int rsrp, required double latency}) async {
    // Avoid duplicate tickets if there's already an active one.
    if (activeTicket != null) return;
    if (rsrp > -95 || latency < 120) return; // threshold not met

    await _createSystemTicket(
      reason: 'Sinyal lemah terdeteksi di lokasi Anda',
      description:
          'Sistem mendeteksi sinyal $rsrp dBm dengan latency ${latency.toStringAsFixed(0)} ms, '
          'di bawah ambang normal. Tiket dibuat otomatis untuk investigasi tim teknis.',
      location: const Coordinates(latitude: -6.2088, longitude: 106.8456),
    );
  }

  /// Called when the user's location falls inside an active area outage.
  Future<void> maybeCreateOutageTicket(AreaIssue issue) async {
    final already = _tickets.any((t) => t.isActive && t.title.contains(issue.title));
    if (already) return;

    await _createSystemTicket(
      reason: 'Terdampak gangguan: ${issue.title}',
      description:
          'Lokasi Anda berada dalam radius gangguan aktif. ${issue.description}',
      location: issue.location,
      type: issue.type == 'network_congestion' ? 'slow_internet' : 'signal_issue',
    );
  }

  // ─── Chat ──────────────────────────────────────────────────────────────────
  Future<void> sendMessage(String content) async {
    final now = DateTime.now();
    final userMsg = ChatMessage(
      id: 'MSG-${now.millisecondsSinceEpoch}',
      role: 'user',
      content: content,
      timestamp: now,
    );
    _chatMessages = [..._chatMessages, userMsg];
    notifyListeners();

    try {
      await insertChatMessage(userMsg, _pendingPhone);
    } catch (e) {
      debugPrint('Save chat error: $e');
    }

    await Future.delayed(const Duration(milliseconds: 700));
    final response = _generateAssistantResponse(content);
    _chatMessages = [..._chatMessages, response];
    notifyListeners();

    try {
      await insertChatMessage(response, _pendingPhone);
    } catch (e) {
      debugPrint('Save assistant msg error: $e');
    }
  }

  ChatMessage _generateAssistantResponse(String userMessage) {
    final lower = userMessage.toLowerCase();
    String content;
    List<String>? suggestions;
    List<QuickAction>? actions;

    // Tagihan & kuota
    if (lower.contains('kuota') || lower.contains('paket') || lower.contains('sisa')) {
      content = 'Kuota utama Anda: 12.4 GB tersisa dari 50 GB (paket LOOP 50GB 5G). '
          'Bonus reward bulan ini: ${(_monthEarnedMb / 1024).toStringAsFixed(1)} GB '
          'dari kapasitas ${(RewardPolicy.monthlyCapMb / 1024).toStringAsFixed(0)} GB.';
      suggestions = ['Cek tagihan', 'Beli paket tambahan', 'Lihat promo'];
    } else if (lower.contains('tagihan') || lower.contains('bayar') || lower.contains('pulsa')) {
      content = 'Tagihan bulan ini: Rp 185.000 (jatuh tempo 25). Status: belum dibayar. '
          'Sisa pulsa: Rp 45.200. Mau saya bantu ingatkan sebelum jatuh tempo?';
      suggestions = ['Cara bayar', 'Cek kuota', 'Aktifkan auto-pay'];
    }
    // Signal & diagnostics
    else if (lower.contains('sinyal') || lower.contains('signal') || lower.contains('lemah')) {
      content = 'Sinyal 5G Anda saat ini: -75 dBm (4 bar), kualitas Baik. '
          'Kalau sinyal lemah hanya di dalam ruangan, kemungkinan ada obstruksi bangunan. '
          'Mau saya bantu jalankan diagnosa interaktif?';
      suggestions = ['Mulai diagnosa', 'Cek BTS terdekat', 'Lihat peta gangguan'];
    }
    // Promo & reward
    else if (lower.contains('promo') || lower.contains('reward') || lower.contains('bonus')) {
      content = 'Promo aktif: Kuota Games Max 5G hanya Rp 25rb/bulan. '
          'Reward Anda: saldo ${_rewardWallet.balanceMb} MB, streak ${_rewardWallet.streakDays} hari. '
          'Scan otomatis berjalan tiap 30 menit — terus aktif untuk tambah kuota!';
      suggestions = ['Klaim kuota', 'Lihat semua promo', 'Cara dapat lebih banyak'];
    }
    // Tiket
    else if (lower.contains('tiket') || lower.contains('lapor') || lower.contains('gangguan')) {
      final active = activeTicket;
      if (active != null) {
        content = 'Tiket aktif Anda: ${active.ticketNumber} (${active.title}). '
          'Status: ${_statusLabel(active.status)}. Tim teknis sudah ditugaskan. '
          'Saya akan kasih tau kalau ada update.';
        suggestions = ['Detail tiket', 'Lihat linimasa', 'Lihat peta'];
      } else {
        content = 'Saat ini tidak ada tiket aktif. Sistem membuat tiket otomatis '
            'kalau mendeteksi gangguan di lokasi Anda — Anda tidak perlu lapor manual.';
        suggestions = ['Cek sinyal', 'Lihat peta gangguan', 'Mulai diagnosa'];
      }
    }
    // Diagnosa interaktif
    else if (lower.contains('diagnosa') || lower.contains('perbaikan')) {
      content = 'Oke, mari diagnosa. Pertanyaan dulu: apakah sinyal lemah terjadi '
          'di dalam ruangan saja, atau juga di luar?';
      suggestions = ['Dalam ruangan saja', 'Juga di luar', 'Di mana-mana'];
      actions = const [
        QuickAction(id: 'qa-diag-outdoor', label: 'Buka Diagnostik', icon: 'speed', action: 'open_diagnostic'),
      ];
    }
    // Default
    else {
      content = 'Halo! Saya Asisten SinyalCare. Saya bisa bantu cek kuota, tagihan, '
          'sinyal, status tiket, promo, dan jalankan diagnosa interaktif. '
          'Coba salah satu saran di bawah ya.';
      suggestions = ['Cek kuota saya', 'Cek sinyal', 'Ada promo apa?', 'Status tiket'];
    }

    return ChatMessage(
      id: 'MSG-AST-${DateTime.now().millisecondsSinceEpoch}',
      role: 'assistant',
      content: content,
      timestamp: DateTime.now(),
      suggestions: suggestions,
      actions: actions,
    );
  }

  String _statusLabel(String status) {
    const labels = {
      'open': 'Terbuka',
      'acknowledged': 'Diakui',
      'in_progress': 'Dalam Proses',
      'pending_customer': 'Menunggu Pelanggan',
      'resolved': 'Terselesaikan',
      'closed': 'Ditutup',
      'escalated': 'Dieskalasi',
    };
    return labels[status] ?? status;
  }

  // ─── Lifecycle ─────────────────────────────────────────────────────────────
  void logout() {
    _autoScanTimer?.cancel();
    _autoScanTimer = null;
    _user = null;
    _isAuthenticated = false;
    _consentAccepted = false;
    _latestOtp = null;
    _tickets = [];
    _areaIssues = [];
    _chatMessages = [];
    _analyticsSamples.clear();
    _autoScanRunning = false;
    _monthYearKey = 0;
    _monthEarnedMb = 0;
    notifyListeners();
  }

  Future<void> refreshAll() async {
    if (!_isAuthenticated) return;
    await _loadAllData();
  }

  @override
  void dispose() {
    _autoScanTimer?.cancel();
    super.dispose();
  }
}
