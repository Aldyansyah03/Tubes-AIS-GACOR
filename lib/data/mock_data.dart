// Mock seed data for SinyalCare 360.
// Heavy datasets (area issues + BTS towers) live in their own files and are
// re-exported here so other modules only need to import mock_data.dart.
export 'area_issues_data.dart' show mockAreaIssues;
export 'bts_towers_data.dart' show mockBtsTowers;

import '../models/models.dart';

// ─── Customer ────────────────────────────────────────────────────────────────
final mockCustomer = Customer(
  id: 'CUST-001',
  name: 'Budi Santoso',
  phoneNumber: '081234567890',
  accountNumber: '1234567890',
  serviceType: '5G',
  registrationDate: DateTime(2023, 1, 15),
  address: const Address(
    street: 'Jl. Sudirman No. 123',
    city: 'Jakarta Selatan',
    province: 'DKI Jakarta',
    postalCode: '12190',
    coordinates: Coordinates(latitude: -6.2088, longitude: 106.8456),
  ),
  preferences: const CustomerPreferences(
    notifications: true,
    autoCompensation: true,
    language: 'id',
  ),
);

// ─── Network ─────────────────────────────────────────────────────────────────
final mockNetworkHealth = NetworkHealth(
  overall: 'good',
  signalStrength: const SignalStrength(
    value: -75,
    bars: 4,
    quality: 'good',
    technology: '5G',
  ),
  latency: const LatencyMetrics(
    current: 45,
    average: 48,
    min: 32,
    max: 65,
    status: 'excellent',
  ),
  packetLoss: const PacketLossMetrics(
    percentage: 0.8,
    packetsLost: 8,
    packetsTotal: 1000,
    status: 'good',
  ),
  bandwidth: const BandwidthMetrics(
    download: 85.5,
    upload: 42.3,
    status: 'excellent',
  ),
  lastUpdated: DateTime.now(),
);

final mockNetworkHistory = List.generate(6, (i) {
  final hoursAgo = 6 - i;
  return NetworkHistoryPoint(
    timestamp: DateTime.now().subtract(Duration(hours: hoursAgo)),
    signalStrength: -78 + (i * 1),
    latency: 52 - (i * 2),
    packetLoss: 1.2 - (i * 0.1),
  );
});

// ─── Tickets (system-generated seed) ─────────────────────────────────────────
final mockTickets = <Ticket>[
  Ticket(
    id: 'TKT-001',
    ticketNumber: 'TKT-20260605-0001',
    customerId: 'CUST-001',
    type: 'signal_issue',
    priority: 'high',
    status: 'in_progress',
    title: 'Sinyal 5G lemah di lokasi Anda',
    description:
        'Sistem mendeteksi sinyal -78 dBm dengan latency 52 ms, di bawah ambang normal. '
        'Tiket dibuat otomatis untuk investigasi tim teknis Telkomsel.',
    createdAt: DateTime.now().subtract(const Duration(days: 2)),
    updatedAt: DateTime.now().subtract(const Duration(hours: 1)),
    sla: SLAStatus(
      targetResolutionTime: 24,
      elapsedTime: 6,
      remainingTime: 18,
      percentageComplete: 25,
      isBreached: false,
    ),
    timeline: [
      TicketTimelineEvent(
        id: 'TL-001',
        timestamp: DateTime.now().subtract(const Duration(days: 2)),
        type: 'created',
        title: 'Tiket Dibuat Otomatis',
        description: 'Sistem mendeteksi gangguan sinyal dan membuat tiket otomatis.',
        actor: 'system',
      ),
      TicketTimelineEvent(
        id: 'TL-002',
        timestamp: DateTime.now().subtract(const Duration(days: 1)),
        type: 'assigned',
        title: 'Ditugaskan ke Tim Teknis',
        description: 'Tiket ditugaskan ke tim lapangan regional Jakarta Selatan.',
        actor: 'support',
      ),
      TicketTimelineEvent(
        id: 'TL-003',
        timestamp: DateTime.now().subtract(const Duration(hours: 1)),
        type: 'status_changed',
        title: 'Tim di Lokasi',
        description: 'Teknisi sedang melakukan pengukuran ulang di BTS terdekat.',
        actor: 'technician',
      ),
    ],
    assignedTo: 'Tim Teknis Jakarta Selatan',
    location: const Coordinates(latitude: -6.2088, longitude: 106.8456),
    attachments: [],
  ),
  Ticket(
    id: 'TKT-002',
    ticketNumber: 'TKT-20260604-0002',
    customerId: 'CUST-001',
    type: 'slow_internet',
    priority: 'medium',
    status: 'resolved',
    title: 'Terdampak gangguan: Kongesti Jaringan Senayan',
    description: 'Lokasi Anda berada dalam radius gangguan aktif. Kecepatan internet menurun.',
    createdAt: DateTime.now().subtract(const Duration(days: 5)),
    updatedAt: DateTime.now().subtract(const Duration(days: 3)),
    resolvedAt: DateTime.now().subtract(const Duration(days: 3)),
    sla: const SLAStatus(
      targetResolutionTime: 24,
      elapsedTime: 20,
      remainingTime: 4,
      percentageComplete: 100,
      isBreached: false,
    ),
    timeline: [
      TicketTimelineEvent(
        id: 'TL-004',
        timestamp: DateTime.now().subtract(const Duration(days: 5)),
        type: 'created',
        title: 'Tiket Dibuat Otomatis',
        description: 'Lokasi Anda terdeteksi dalam radius gangguan area.',
        actor: 'system',
      ),
      TicketTimelineEvent(
        id: 'TL-005',
        timestamp: DateTime.now().subtract(const Duration(days: 3)),
        type: 'resolved',
        title: 'Terselesaikan',
        description: 'Kongesti teratasi, kecepatan kembali normal.',
        actor: 'technician',
      ),
    ],
    location: const Coordinates(latitude: -6.2297, longitude: 106.8031),
    attachments: [],
  ),
];

// ─── Chat ─────────────────────────────────────────────────────────────────────
final mockChatMessages = <ChatMessage>[
  ChatMessage(
    id: 'MSG-001',
    role: 'assistant',
    content: 'Halo! Saya Asisten SinyalCare 360. Saya bisa bantu cek kuota, tagihan, '
        'sinyal, status tiket, promo, dan jalankan diagnosa interaktif. Ada yang bisa saya bantu?',
    timestamp: DateTime.now().subtract(const Duration(hours: 1)),
    suggestions: [
      'Cek kuota saya',
      'Cek sinyal',
      'Ada promo apa?',
      'Status tiket',
    ],
  ),
];
