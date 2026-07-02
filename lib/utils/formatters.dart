import 'package:intl/intl.dart';

String formatDate(DateTime date) {
  return DateFormat('d MMMM yyyy', 'id_ID').format(date);
}

String formatDateTime(DateTime date) {
  return DateFormat('d MMMM yyyy, HH:mm', 'id_ID').format(date);
}

String formatTime(DateTime date) {
  return DateFormat('HH:mm').format(date);
}

String formatRelativeTime(DateTime date) {
  final now = DateTime.now();
  final diff = now.difference(date);

  if (diff.inMinutes < 1) return 'Baru saja';
  if (diff.inMinutes < 60) return '${diff.inMinutes} menit yang lalu';
  if (diff.inHours < 24) return '${diff.inHours} jam yang lalu';
  if (diff.inDays < 7) return '${diff.inDays} hari yang lalu';
  return formatDate(date);
}

String formatTimeAgo(DateTime date) {
  final now = DateTime.now();
  final diff = now.difference(date);

  if (diff.inMinutes < 1) return 'Just now';
  if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
  if (diff.inHours < 24) return '${diff.inHours}h ago';
  if (diff.inDays < 7) return '${diff.inDays}d ago';
  return formatDate(date);
}

String formatCurrency(double amount) {
  final formatter = NumberFormat.currency(
    locale: 'id_ID',
    symbol: 'Rp ',
    decimalDigits: 0,
  );
  return formatter.format(amount);
}

String formatNumber(num value) {
  return NumberFormat('#,###', 'id_ID').format(value);
}

String formatDataSize(double sizeInMB) {
  if (sizeInMB >= 1024) {
    return '${(sizeInMB / 1024).toStringAsFixed(1)} GB';
  }
  return '${sizeInMB.toStringAsFixed(0)} MB';
}

String formatSignalStrength(int value) => '$value dBm';

String formatLatency(int ms) => '$ms ms';

String formatPercentage(double value, {int decimals = 1}) =>
    '${value.toStringAsFixed(decimals)}%';

String formatBandwidth(double mbps) => '${mbps.toStringAsFixed(1)} Mbps';

String formatPhoneNumber(String phone) {
  final cleaned = phone.replaceAll(RegExp(r'\D'), '');
  if (cleaned.length >= 11) {
    return '${cleaned.substring(0, 4)}-${cleaned.substring(4, 8)}-${cleaned.substring(8)}';
  }
  return phone;
}

String maskPhoneNumber(String phone) {
  if (phone.length < 7) return phone;
  final start = phone.substring(0, 4);
  final end = phone.substring(phone.length - 3);
  return '$start****$end';
}

String formatDuration(double hours) {
  if (hours < 1) {
    return '${(hours * 60).round()} menit';
  }
  if (hours < 24) {
    return '${hours.round()} jam';
  }
  final days = (hours / 24).floor();
  final remaining = (hours % 24).round();
  if (remaining == 0) return '$days hari';
  return '$days hari $remaining jam';
}

String ticketStatusLabel(String status) {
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

String compensationStatusLabel(String status) {
  const labels = {
    'pending': 'Menunggu',
    'approved': 'Disetujui',
    'rejected': 'Ditolak',
    'disbursed': 'Dicairkan',
    'expired': 'Kedaluwarsa',
  };
  return labels[status] ?? status;
}

String healthLabel(String status) {
  const labels = {
    'excellent': 'Sangat Baik',
    'good': 'Baik',
    'fair': 'Cukup',
    'poor': 'Buruk',
    'critical': 'Kritis',
  };
  return labels[status] ?? status;
}

String ticketTypeLabel(String type) {
  const labels = {
    'signal_issue': 'Masalah Sinyal',
    'no_service': 'Tidak Ada Layanan',
    'slow_internet': 'Internet Lambat',
    'intermittent_connection': 'Koneksi Putus-Putus',
    'billing': 'Tagihan',
    'other': 'Lainnya',
  };
  return labels[type] ?? type;
}

String issueTypeLabel(String type) {
  const labels = {
    'tower_maintenance': 'Pemeliharaan Tower',
    'network_congestion': 'Kongesti Jaringan',
    'equipment_failure': 'Kerusakan Perangkat',
    'weather_related': 'Gangguan Cuaca',
    'fiber_cut': 'Kabel Fiber Putus',
    'power_outage': 'Pemadaman Listrik',
  };
  return labels[type] ?? type;
}

String issueSeverityLabel(String severity) {
  const labels = {
    'minor': 'Ringan',
    'moderate': 'Sedang',
    'major': 'Besar',
    'critical': 'Kritis',
  };
  return labels[severity] ?? severity;
}

int healthScore(String status) {
  const scores = {
    'excellent': 100,
    'good': 80,
    'fair': 60,
    'poor': 40,
    'critical': 20,
  };
  return scores[status] ?? 0;
}
