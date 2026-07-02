// All models for SinyalCare 360

// ─── Auth ───────────────────────────────────────────────────────────────────
class AuthUser {
  final String id;
  final String name;
  final String phoneNumber;
  final String msisdn;
  final String planName;
  final String city;
  final String joinedAt;

  const AuthUser({
    required this.id,
    required this.name,
    required this.phoneNumber,
    required this.msisdn,
    required this.planName,
    required this.city,
    required this.joinedAt,
  });
}

class ConsentPreferences {
  final bool acceptedTerms;
  final bool allowLocation;
  final bool allowIpAddress;
  final bool allowNetworkMetrics;
  final bool allowDeviceInfo;
  final bool allowBackgroundTests;

  const ConsentPreferences({
    this.acceptedTerms = false,
    this.allowLocation = true,
    this.allowIpAddress = true,
    this.allowNetworkMetrics = true,
    this.allowDeviceInfo = true,
    this.allowBackgroundTests = false,
  });

  ConsentPreferences copyWith({
    bool? acceptedTerms,
    bool? allowLocation,
    bool? allowIpAddress,
    bool? allowNetworkMetrics,
    bool? allowDeviceInfo,
    bool? allowBackgroundTests,
  }) {
    return ConsentPreferences(
      acceptedTerms: acceptedTerms ?? this.acceptedTerms,
      allowLocation: allowLocation ?? this.allowLocation,
      allowIpAddress: allowIpAddress ?? this.allowIpAddress,
      allowNetworkMetrics: allowNetworkMetrics ?? this.allowNetworkMetrics,
      allowDeviceInfo: allowDeviceInfo ?? this.allowDeviceInfo,
      allowBackgroundTests: allowBackgroundTests ?? this.allowBackgroundTests,
    );
  }
}

class RewardWallet {
  final int balanceMb;
  final int lifetimeEarnedMb;
  final String? lastRewardAt;
  final int streakDays;

  const RewardWallet({
    this.balanceMb = 0,
    this.lifetimeEarnedMb = 0,
    this.lastRewardAt,
    this.streakDays = 0,
  });

  RewardWallet copyWith({
    int? balanceMb,
    int? lifetimeEarnedMb,
    String? lastRewardAt,
    int? streakDays,
  }) {
    return RewardWallet(
      balanceMb: balanceMb ?? this.balanceMb,
      lifetimeEarnedMb: lifetimeEarnedMb ?? this.lifetimeEarnedMb,
      lastRewardAt: lastRewardAt ?? this.lastRewardAt,
      streakDays: streakDays ?? this.streakDays,
    );
  }
}

class AnalyticsSample {
  final String id;
  final DateTime timestamp;
  final String source; // 'auto_scan' | 'manual_speedtest' | 'diagnostic' | 'background_ping'
  final String ipAddress;
  final SampleLocation approximateLocation;
  final SampleNetwork network;
  final SampleDevice device;
  final int rewardMb;
  final bool uploaded;

  const AnalyticsSample({
    required this.id,
    required this.timestamp,
    required this.source,
    required this.ipAddress,
    required this.approximateLocation,
    required this.network,
    required this.device,
    required this.rewardMb,
    this.uploaded = false,
  });
}

class SampleLocation {
  final double lat;
  final double lng;
  final int accuracyMeters;
  final String city;

  const SampleLocation({
    required this.lat,
    required this.lng,
    required this.accuracyMeters,
    required this.city,
  });
}

class SampleNetwork {
  final String radio; // '4G' | '5G'
  final int rsrp;
  final int rsrq;
  final int sinr;
  final int latencyMs;
  final int jitterMs;
  final double packetLossPct;
  final double downloadMbps;
  final double uploadMbps;

  const SampleNetwork({
    required this.radio,
    required this.rsrp,
    required this.rsrq,
    required this.sinr,
    required this.latencyMs,
    required this.jitterMs,
    required this.packetLossPct,
    required this.downloadMbps,
    required this.uploadMbps,
  });
}

class SampleDevice {
  final String model;
  final String os;
  final String appVersion;

  const SampleDevice({
    required this.model,
    required this.os,
    required this.appVersion,
  });
}

// ─── Customer ────────────────────────────────────────────────────────────────
class Customer {
  final String id;
  final String name;
  final String phoneNumber;
  final String accountNumber;
  final String serviceType;
  final DateTime registrationDate;
  final Address address;
  final CustomerPreferences preferences;

  const Customer({
    required this.id,
    required this.name,
    required this.phoneNumber,
    required this.accountNumber,
    required this.serviceType,
    required this.registrationDate,
    required this.address,
    required this.preferences,
  });
}

class Address {
  final String street;
  final String city;
  final String province;
  final String postalCode;
  final Coordinates coordinates;

  const Address({
    required this.street,
    required this.city,
    required this.province,
    required this.postalCode,
    required this.coordinates,
  });
}

class Coordinates {
  final double latitude;
  final double longitude;

  const Coordinates({required this.latitude, required this.longitude});
}

class CustomerPreferences {
  final bool notifications;
  final bool autoCompensation;
  final String language;

  const CustomerPreferences({
    required this.notifications,
    required this.autoCompensation,
    required this.language,
  });
}

// ─── Network ─────────────────────────────────────────────────────────────────
class NetworkHealth {
  final String overall; // excellent | good | fair | poor | critical
  final SignalStrength signalStrength;
  final LatencyMetrics latency;
  final PacketLossMetrics packetLoss;
  final BandwidthMetrics bandwidth;
  final DateTime lastUpdated;

  const NetworkHealth({
    required this.overall,
    required this.signalStrength,
    required this.latency,
    required this.packetLoss,
    required this.bandwidth,
    required this.lastUpdated,
  });
}

class SignalStrength {
  final int value; // -120 to -40 dBm
  final int bars; // 0-5
  final String quality;
  final String technology; // '4G' | '5G'

  const SignalStrength({
    required this.value,
    required this.bars,
    required this.quality,
    required this.technology,
  });
}

class LatencyMetrics {
  final int current;
  final int average;
  final int min;
  final int max;
  final String status;

  const LatencyMetrics({
    required this.current,
    required this.average,
    required this.min,
    required this.max,
    required this.status,
  });
}

class PacketLossMetrics {
  final double percentage;
  final int packetsLost;
  final int packetsTotal;
  final String status;

  const PacketLossMetrics({
    required this.percentage,
    required this.packetsLost,
    required this.packetsTotal,
    required this.status,
  });
}

class BandwidthMetrics {
  final double download;
  final double upload;
  final String status;

  const BandwidthMetrics({
    required this.download,
    required this.upload,
    required this.status,
  });
}

class NetworkHistoryPoint {
  final DateTime timestamp;
  final int signalStrength;
  final int latency;
  final double packetLoss;

  const NetworkHistoryPoint({
    required this.timestamp,
    required this.signalStrength,
    required this.latency,
    required this.packetLoss,
  });
}

class DiagnosticResult {
  final String id;
  final DateTime timestamp;
  final int duration;
  final NetworkHealth metrics;
  final List<DiagnosticIssue> issues;
  final List<String> recommendations;

  const DiagnosticResult({
    required this.id,
    required this.timestamp,
    required this.duration,
    required this.metrics,
    required this.issues,
    required this.recommendations,
  });
}

class DiagnosticIssue {
  final String type;
  final String severity;
  final String description;
  final List<String> possibleCauses;

  const DiagnosticIssue({
    required this.type,
    required this.severity,
    required this.description,
    required this.possibleCauses,
  });
}

// ─── Ticket ──────────────────────────────────────────────────────────────────
class Ticket {
  final String id;
  final String ticketNumber;
  final String customerId;
  final String type;
  final String priority;
  final String status;
  final String title;
  final String description;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? resolvedAt;
  final SLAStatus sla;
  final List<TicketTimelineEvent> timeline;
  final String? assignedTo;
  final Coordinates location;
  final List<Attachment> attachments;

  const Ticket({
    required this.id,
    required this.ticketNumber,
    required this.customerId,
    required this.type,
    required this.priority,
    required this.status,
    required this.title,
    required this.description,
    required this.createdAt,
    required this.updatedAt,
    this.resolvedAt,
    required this.sla,
    required this.timeline,
    this.assignedTo,
    required this.location,
    required this.attachments,
  });

  Ticket copyWith({
    String? status,
    String? assignedTo,
    DateTime? updatedAt,
    SLAStatus? sla,
    List<TicketTimelineEvent>? timeline,
  }) {
    return Ticket(
      id: id,
      ticketNumber: ticketNumber,
      customerId: customerId,
      type: type,
      priority: priority,
      status: status ?? this.status,
      title: title,
      description: description,
      createdAt: createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      resolvedAt: resolvedAt,
      sla: sla ?? this.sla,
      timeline: timeline ?? this.timeline,
      assignedTo: assignedTo ?? this.assignedTo,
      location: location,
      attachments: attachments,
    );
  }

  bool get isActive =>
      status != 'resolved' && status != 'closed';
}

class SLAStatus {
  final int targetResolutionTime;
  final double elapsedTime;
  final double remainingTime;
  final double percentageComplete;
  final bool isBreached;
  final DateTime? breachTime;

  const SLAStatus({
    required this.targetResolutionTime,
    required this.elapsedTime,
    required this.remainingTime,
    required this.percentageComplete,
    required this.isBreached,
    this.breachTime,
  });
}

class TicketTimelineEvent {
  final String id;
  final DateTime timestamp;
  final String type;
  final String title;
  final String description;
  final String actor;

  const TicketTimelineEvent({
    required this.id,
    required this.timestamp,
    required this.type,
    required this.title,
    required this.description,
    required this.actor,
  });
}

class Attachment {
  final String id;
  final String filename;
  final String url;
  final String type;
  final int size;
  final DateTime uploadedAt;

  const Attachment({
    required this.id,
    required this.filename,
    required this.url,
    required this.type,
    required this.size,
    required this.uploadedAt,
  });
}

// ─── Booking ─────────────────────────────────────────────────────────────────
class Booking {
  final String id;
  final String customerId;
  final String? ticketId;
  final String type;
  final String status;
  final DateTime scheduledDate;
  final TimeSlot scheduledTime;
  final Coordinates location;
  final String address;
  final TechnicianInfo? technician;
  final String? notes;
  final DateTime createdAt;
  final DateTime? confirmedAt;
  final DateTime? completedAt;
  final DateTime? cancelledAt;

  const Booking({
    required this.id,
    required this.customerId,
    this.ticketId,
    required this.type,
    required this.status,
    required this.scheduledDate,
    required this.scheduledTime,
    required this.location,
    required this.address,
    this.technician,
    this.notes,
    required this.createdAt,
    this.confirmedAt,
    this.completedAt,
    this.cancelledAt,
  });
}

class TimeSlot {
  final String start;
  final String end;
  final String label;

  const TimeSlot({required this.start, required this.end, required this.label});
}

class TechnicianInfo {
  final String id;
  final String name;
  final String phone;
  final double rating;
  final List<String> specialization;

  const TechnicianInfo({
    required this.id,
    required this.name,
    required this.phone,
    required this.rating,
    required this.specialization,
  });
}

class AvailableSlot {
  final DateTime date;
  final List<TimeSlot> slots;

  const AvailableSlot({required this.date, required this.slots});
}

// ─── Compensation ─────────────────────────────────────────────────────────────
class Compensation {
  final String id;
  final String customerId;
  final String? ticketId;
  final String type;
  final String status;
  final double amount;
  final String unit; // 'IDR' | 'MB' | 'GB'
  final EligibilityCheck eligibility;
  final DateTime requestedAt;
  final DateTime? approvedAt;
  final DateTime? disbursedAt;
  final DateTime? expiresAt;
  final String reason;

  const Compensation({
    required this.id,
    required this.customerId,
    this.ticketId,
    required this.type,
    required this.status,
    required this.amount,
    required this.unit,
    required this.eligibility,
    required this.requestedAt,
    this.approvedAt,
    this.disbursedAt,
    this.expiresAt,
    required this.reason,
  });
}

class EligibilityCheck {
  final bool isEligible;
  final List<String> reasons;
  final double calculatedAmount;

  const EligibilityCheck({
    required this.isEligible,
    required this.reasons,
    required this.calculatedAmount,
  });
}

// ─── Area Issue ───────────────────────────────────────────────────────────────
class AreaIssue {
  final String id;
  final String type;
  final String severity;
  final String title;
  final String description;
  final Coordinates location;
  final String address;
  final int radius;
  final int affectedUsers;
  final DateTime reportedAt;
  final DateTime? estimatedResolution;
  final String status;
  final List<IssueUpdate> updates;

  const AreaIssue({
    required this.id,
    required this.type,
    required this.severity,
    required this.title,
    required this.description,
    required this.location,
    required this.address,
    required this.radius,
    required this.affectedUsers,
    required this.reportedAt,
    this.estimatedResolution,
    required this.status,
    required this.updates,
  });
}

class IssueUpdate {
  final String id;
  final DateTime timestamp;
  final String message;
  final String author;

  const IssueUpdate({
    required this.id,
    required this.timestamp,
    required this.message,
    required this.author,
  });
}

// ─── Assistant ────────────────────────────────────────────────────────────────
class ChatMessage {
  final String id;
  final String role; // 'user' | 'assistant' | 'system'
  final String content;
  final DateTime timestamp;
  final List<String>? suggestions;
  final List<QuickAction>? actions;

  const ChatMessage({
    required this.id,
    required this.role,
    required this.content,
    required this.timestamp,
    this.suggestions,
    this.actions,
  });
}

class QuickAction {
  final String id;
  final String label;
  final String icon;
  final String action;

  const QuickAction({
    required this.id,
    required this.label,
    required this.icon,
    required this.action,
  });
}

// ─── BTS Tower ───────────────────────────────────────────────────────────────
class BtsTower {
  final String id;
  final String siteId;
  final String name;
  final String technology; // '2G' | '3G' | '4G' | '5G'
  final Coordinates location;
  final String city;
  final String province;
  final String status; // 'operational' | 'degraded' | 'maintenance' | 'offline'
  final int coverageRadiusM;
  // Untuk BTS bermasalah: info gangguan yang melekat (nullable bila operasional).
  final String? incidentType;
  final String? incidentTitle;
  final String? incidentDescription;
  final int affectedUsers;
  final DateTime? estimatedResolution;

  const BtsTower({
    required this.id,
    required this.siteId,
    required this.name,
    required this.technology,
    required this.location,
    required this.city,
    required this.province,
    required this.status,
    required this.coverageRadiusM,
    this.incidentType,
    this.incidentTitle,
    this.incidentDescription,
    this.affectedUsers = 0,
    this.estimatedResolution,
  });

  /// True bila BTS sedang bermasalah (bukan operasional penuh).
  bool get hasIncident => status != 'operational';
}
