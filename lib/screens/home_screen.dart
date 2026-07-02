// taste-skill v2: Hero fits viewport, single accent, asymmetric layout
// No mesh blobs, no version labels, no decorative status dots
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import '../providers/app_provider.dart';
import '../data/mock_data.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';
import '../widgets/app_widgets.dart';
import '../models/models.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _fadeCtrl;
  late Animation<double> _fade;

  @override
  void initState() {
    super.initState();
    _fadeCtrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 600));
    _fade = CurvedAnimation(parent: _fadeCtrl, curve: Curves.easeOut);
    _fadeCtrl.forward();
  }

  @override
  void dispose() {
    _fadeCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AppProvider>();
    final user = provider.user;
    final network = provider.latestNetworkHealth;
    final score = healthScore(network.overall);
    final displayPhone = user?.phoneNumber ?? mockCustomer.phoneNumber;
    final firstName = (user?.name ?? mockCustomer.name).split(' ').first;
    final activeTicket = provider.activeTicket;
    final latestSample =
        provider.analyticsSamples.isNotEmpty ? provider.analyticsSamples.first : null;
    final wallet = provider.rewardWallet;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: FadeTransition(
        opacity: _fade,
        child: CustomScrollView(
          physics: const BouncingScrollPhysics(),
          slivers: [
            // ── Hero panel (dark, fills above fold) ──────────────────────────
            SliverToBoxAdapter(
              child: _HeroPanel(
                firstName: firstName,
                displayPhone: displayPhone,
                city: user?.city ?? mockCustomer.address.city,
                planName: user?.planName ?? mockCustomer.serviceType,
                onLogout: () => context.read<AppProvider>().logout(),
                score: score,
                networkOverall: network.overall,
                signalTech: network.signalStrength.technology,
                activeTicketNum: activeTicket?.ticketNumber,
                lastScanLabel: latestSample != null
                    ? formatTimeAgo(latestSample.timestamp)
                    : 'Belum pernah',
                onDiagnostic: () => context.push('/signal-diagnostic'),
                onMap: () => context.push('/issue-map'),
                onTickets: () => context.push('/ticket-tracking'),
              ),
            ),

            // ── Content area ─────────────────────────────────────────────────
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
              sliver: SliverList(
                delegate: SliverChildListDelegate([
                  // Reward tile
                  _RewardTile(
                    wallet: wallet,
                    sampleCount: provider.analyticsSamples.length,
                    latestSample: latestSample,
                    monthEarnedMb: provider.monthEarnedMb,
                    monthlyCapMb: provider.monthlyCapMb,
                    autoScanRunning: provider.autoScanRunning,
                    lastScanAt: provider.lastScanAt,
                    onManualScan: () => provider.runNetworkScan('manual_speedtest'),
                  ),
                  const SizedBox(height: 12),

                  // Health score card — asymmetric layout
                  _NetworkHealthCard(network: network, score: score),
                  const SizedBox(height: 12),

                  // Signal + metrics — 2-column grid
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: _SignalCard(strength: network.signalStrength),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _LatencyCard(
                          latency: network.latency,
                          packetLoss: network.packetLoss,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),

                  // Bandwidth card
                  _BandwidthCard(bandwidth: network.bandwidth),
                  const SizedBox(height: 16),

                  // Quick actions — 3-column compact grid
                  _QuickActionsSection(
                    onAction: (action) => _handleAction(context, action),
                  ),
                  const SizedBox(height: 80),
                ]),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _handleAction(BuildContext context, String action) {
    switch (action) {
      case 'check_signal':
        context.push('/signal-diagnostic');
      case 'view_tickets':
        context.push('/ticket-tracking');
      case 'view_issues':
        context.push('/issue-map');
      case 'show_faq':
        context.push('/assistant');
      case 'view_profile':
        context.push('/profile');
    }
  }
}

// ── Hero panel ────────────────────────────────────────────────────────────────
class _HeroPanel extends StatelessWidget {
  final String firstName;
  final String displayPhone;
  final String city;
  final String planName;
  final VoidCallback onLogout;
  final int score;
  final String networkOverall;
  final String signalTech;
  final String? activeTicketNum;
  final String lastScanLabel;
  final VoidCallback onDiagnostic;
  final VoidCallback onMap;
  final VoidCallback onTickets;

  const _HeroPanel({
    required this.firstName,
    required this.displayPhone,
    required this.city,
    required this.planName,
    required this.onLogout,
    required this.score,
    required this.networkOverall,
    required this.signalTech,
    required this.activeTicketNum,
    required this.lastScanLabel,
    required this.onDiagnostic,
    required this.onMap,
    required this.onTickets,
  });

  @override
  Widget build(BuildContext context) {
    final healthColor = AppColors.healthColor(networkOverall);

    return Container(
      decoration: const BoxDecoration(
        color: AppColors.ink,
      ),
      child: SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Top bar
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  // Brand mark
                  Container(
                    width: 32,
                    height: 32,
                    decoration: BoxDecoration(
                      color: AppColors.primary,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Icon(Icons.cell_tower, color: Colors.white, size: 18),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'SinyalCare 360',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            letterSpacing: -0.3,
                          ),
                        ),
                        Text(
                          planName,
                          style: TextStyle(
                            color: AppColors.n500,
                            fontSize: 11,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                  GestureDetector(
                    onTap: onLogout,
                    child: Container(
                      padding: const EdgeInsets.all(7),
                      decoration: BoxDecoration(
                        color: AppColors.n800,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Icon(Icons.logout_rounded, size: 15, color: AppColors.n400),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Asymmetric hero — score left, info right (not centered)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Score dial
                  _ScoreDial(score: score, status: networkOverall, color: healthColor),
                  const SizedBox(width: 20),
                  // Right side
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Halo, $firstName',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 22,
                            fontWeight: FontWeight.w800,
                            letterSpacing: -0.5,
                            height: 1.1,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          '$displayPhone · $city',
                          style: TextStyle(color: AppColors.n400, fontSize: 12),
                        ),
                        const SizedBox(height: 14),
                        // Status chips — inline, not a card
                        Row(
                          children: [
                            _StatusChip(
                              label: '$signalTech Stable',
                              color: healthColor,
                            ),
                            const SizedBox(width: 6),
                            _StatusChip(
                              label: 'No Outage',
                              color: AppColors.success,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // CTA row
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Row(
                children: [
                  Expanded(
                    flex: 3,
                    child: _HeroButton(
                      label: 'Diagnostik',
                      icon: Icons.cell_tower_rounded,
                      primary: true,
                      onTap: onDiagnostic,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    flex: 2,
                    child: _HeroButton(
                      label: 'Peta Area',
                      icon: Icons.map_rounded,
                      primary: false,
                      onTap: onMap,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Status rail — minimal, two cells
            Container(
              margin: const EdgeInsets.fromLTRB(20, 0, 20, 20),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                color: AppColors.ink2,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.n800),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: _RailCell(
                      label: 'Scan terakhir',
                      value: lastScanLabel,
                      icon: Icons.access_time_rounded,
                    ),
                  ),
                  Container(width: 1, height: 28, color: AppColors.n800),
                  Expanded(
                    child: GestureDetector(
                      onTap: onTickets,
                      child: _RailCell(
                        label: 'Tiket aktif',
                        value: activeTicketNum != null
                            ? '#${activeTicketNum!.substring(activeTicketNum!.length - 4)}'
                            : 'Tidak ada',
                        icon: Icons.confirmation_number_rounded,
                        hasArrow: activeTicketNum != null,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ScoreDial extends StatelessWidget {
  final int score;
  final String status;
  final Color color;

  const _ScoreDial({required this.score, required this.status, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 80,
      height: 80,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: color.withAlpha(20),
        border: Border.all(color: color.withAlpha(120), width: 2.5),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            '$score',
            style: TextStyle(
              color: color,
              fontSize: 26,
              fontWeight: FontWeight.w800,
              height: 1,
            ),
          ),
          Text(
            '/100',
            style: TextStyle(color: AppColors.n500, fontSize: 10),
          ),
        ],
      ),
    );
  }
}

class _StatusChip extends StatelessWidget {
  final String label;
  final Color color;

  const _StatusChip({required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withAlpha(26),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: color.withAlpha(60)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(width: 5, height: 5, decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
          const SizedBox(width: 5),
          Text(label, style: TextStyle(color: color, fontSize: 11, fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }
}

class _HeroButton extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool primary;
  final VoidCallback onTap;

  const _HeroButton({required this.label, required this.icon, required this.primary, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 11),
        decoration: BoxDecoration(
          color: primary ? AppColors.primary : AppColors.ink2,
          borderRadius: BorderRadius.circular(10),
          border: primary ? null : Border.all(color: AppColors.n700),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 16, color: Colors.white),
            const SizedBox(width: 6),
            Text(
              label,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 13,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _RailCell extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final bool hasArrow;

  const _RailCell({required this.label, required this.value, required this.icon, this.hasArrow = false});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 13, color: AppColors.n500),
        const SizedBox(width: 8),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: TextStyle(fontSize: 10, color: AppColors.n500)),
              Text(
                value,
                style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w700),
              ),
            ],
          ),
        ),
        if (hasArrow) Icon(Icons.chevron_right_rounded, size: 14, color: AppColors.n500),
      ],
    );
  }
}

// ── Reward tile ──────────────────────────────────────────────────────────────
class _RewardTile extends StatelessWidget {
  final RewardWallet wallet;
  final int sampleCount;
  final AnalyticsSample? latestSample;
  final int monthEarnedMb;
  final int monthlyCapMb;
  final bool autoScanRunning;
  final DateTime? lastScanAt;
  final VoidCallback onManualScan;

  const _RewardTile({
    required this.wallet,
    required this.sampleCount,
    required this.latestSample,
    required this.monthEarnedMb,
    required this.monthlyCapMb,
    required this.autoScanRunning,
    required this.lastScanAt,
    required this.onManualScan,
  });

  double get _monthProgressGb => monthEarnedMb / 1024;
  double get _capGb => monthlyCapMb / 1024;

  @override
  Widget build(BuildContext context) {
    final capReached = monthEarnedMb >= monthlyCapMb;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.inkCard,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.card_giftcard_rounded, size: 16, color: AppColors.warning),
              const SizedBox(width: 6),
              Text(
                'NETWORK REWARD',
                style: TextStyle(
                  color: AppColors.n400,
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.8,
                ),
              ),
              const Spacer(),
              // Auto-scan indicator
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: (autoScanRunning ? AppColors.success : AppColors.n700).withValues(alpha: 0.25),
                  borderRadius: BorderRadius.circular(99),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      autoScanRunning ? Icons.sync_rounded : Icons.pause_circle_outline_rounded,
                      size: 11,
                      color: autoScanRunning ? AppColors.success : AppColors.n500,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      autoScanRunning ? 'Auto-scan aktif' : 'Menunggu',
                      style: TextStyle(
                        color: autoScanRunning ? AppColors.success : AppColors.n500,
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '${wallet.balanceMb}',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 32,
                  fontWeight: FontWeight.w800,
                  height: 1,
                  letterSpacing: -1,
                ),
              ),
              const SizedBox(width: 4),
              Padding(
                padding: const EdgeInsets.only(bottom: 3),
                child: Text('MB saldo', style: TextStyle(color: AppColors.n400, fontSize: 14, fontWeight: FontWeight.w600)),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            '$sampleCount scan terkirim · Lifetime ${wallet.lifetimeEarnedMb} MB',
            style: TextStyle(color: AppColors.n500, fontSize: 12),
          ),

          // Monthly cap progress
          const SizedBox(height: 12),
          Row(
            children: [
              Icon(Icons.calendar_month_rounded, size: 12, color: AppColors.n500),
              const SizedBox(width: 5),
              Text(
                'Bonus bulan ini',
                style: TextStyle(color: AppColors.n500, fontSize: 11, fontWeight: FontWeight.w600),
              ),
              const Spacer(),
              Text(
                '${_monthProgressGb.toStringAsFixed(2)} / ${_capGb.toStringAsFixed(0)} GB',
                style: TextStyle(
                  color: capReached ? AppColors.warning : Colors.white,
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: (monthEarnedMb / monthlyCapMb).clamp(0.0, 1.0),
              minHeight: 6,
              backgroundColor: AppColors.n700,
              valueColor: AlwaysStoppedAnimation<Color>(
                capReached ? AppColors.warning : AppColors.success,
              ),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            capReached
                ? 'Cap bulanan tercapai — scan lanjutan tetap berjalan, tapi tanpa bonus'
                : 'Kuota otomatis masuk tiap scan valid',
            style: TextStyle(
              color: capReached ? AppColors.warning : AppColors.n500,
              fontSize: 10.5,
            ),
          ),

          if (latestSample != null) ...[
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: AppColors.success.withAlpha(20),
                borderRadius: BorderRadius.circular(6),
                border: Border.all(color: AppColors.success.withAlpha(40)),
              ),
              child: Row(
                children: [
                  Icon(Icons.add_circle_rounded, size: 13, color: AppColors.success),
                  const SizedBox(width: 5),
                  Text(
                    latestSample!.rewardMb > 0
                        ? '+${latestSample!.rewardMb} MB'
                        : 'Scan tercatat',
                    style: TextStyle(color: AppColors.success, fontSize: 12, fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      '${latestSample!.network.radio} · ${latestSample!.network.downloadMbps.toStringAsFixed(0)} Mbps',
                      style: TextStyle(color: AppColors.n400, fontSize: 11),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

// ── Network health card ───────────────────────────────────────────────────────
class _NetworkHealthCard extends StatelessWidget {
  final dynamic network;
  final int score;

  const _NetworkHealthCard({required this.network, required this.score});

  @override
  Widget build(BuildContext context) {
    final color = AppColors.healthColor(network.overall as String);
    return AppCard(
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Network Health',
                  style: TextStyle(fontSize: 11, color: AppColors.n400, fontWeight: FontWeight.w600, letterSpacing: 0.4),
                ),
                const SizedBox(height: 4),
                Text(
                  healthLabel(network.overall as String),
                  style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700, color: AppColors.n900),
                ),
                const SizedBox(height: 8),
                ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: LinearProgressIndicator(
                    value: score / 100,
                    minHeight: 5,
                    backgroundColor: AppColors.n100,
                    valueColor: AlwaysStoppedAnimation(color),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Diperbarui ${formatRelativeTime(network.lastUpdated as DateTime)}',
                  style: TextStyle(fontSize: 11, color: AppColors.n400),
                ),
              ],
            ),
          ),
          const SizedBox(width: 16),
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              color: color.withAlpha(18),
              shape: BoxShape.circle,
              border: Border.all(color: color.withAlpha(80), width: 2),
            ),
            child: Center(
              child: Text(
                '$score',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: color, height: 1),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ── Signal card ────────────────────────────────────────────────────────────────
class _SignalCard extends StatelessWidget {
  final dynamic strength;

  const _SignalCard({required this.strength});

  @override
  Widget build(BuildContext context) {
    final color = AppColors.healthColor(strength.quality as String);
    return AppCard(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Sinyal', style: TextStyle(fontSize: 11, color: AppColors.n400, fontWeight: FontWeight.w600)),
          const SizedBox(height: 8),
          SignalBars(bars: strength.bars as int, quality: strength.quality as String, size: 22),
          const SizedBox(height: 6),
          Text(
            formatSignalStrength(strength.value as int),
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: color),
          ),
          Text(
            strength.technology as String,
            style: TextStyle(fontSize: 11, color: AppColors.n500),
          ),
        ],
      ),
    );
  }
}

// ── Latency card ──────────────────────────────────────────────────────────────
class _LatencyCard extends StatelessWidget {
  final dynamic latency;
  final dynamic packetLoss;

  const _LatencyCard({required this.latency, required this.packetLoss});

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Latency', style: TextStyle(fontSize: 11, color: AppColors.n400, fontWeight: FontWeight.w600)),
          const SizedBox(height: 8),
          Text(
            formatLatency(latency.current as int),
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w800,
              color: AppColors.healthColor(latency.status as String),
            ),
          ),
          const SizedBox(height: 6),
          Text('Packet loss', style: TextStyle(fontSize: 10, color: AppColors.n400)),
          Text(
            formatPercentage(packetLoss.percentage as double),
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: AppColors.healthColor(packetLoss.status as String),
            ),
          ),
        ],
      ),
    );
  }
}

// ── Bandwidth card ────────────────────────────────────────────────────────────
class _BandwidthCard extends StatelessWidget {
  final dynamic bandwidth;

  const _BandwidthCard({required this.bandwidth});

  @override
  Widget build(BuildContext context) {
    final color = AppColors.healthColor(bandwidth.status as String);
    return AppCard(
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Download', style: TextStyle(fontSize: 11, color: AppColors.n400, fontWeight: FontWeight.w500)),
                const SizedBox(height: 2),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      (bandwidth.download as double).toStringAsFixed(0),
                      style: TextStyle(fontSize: 24, fontWeight: FontWeight.w800, color: color, height: 1),
                    ),
                    Padding(
                      padding: const EdgeInsets.only(bottom: 2),
                      child: Text(' Mbps', style: TextStyle(fontSize: 11, color: AppColors.n500)),
                    ),
                  ],
                ),
              ],
            ),
          ),
          Container(width: 1, height: 36, color: AppColors.border),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(left: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Upload', style: TextStyle(fontSize: 11, color: AppColors.n400, fontWeight: FontWeight.w500)),
                  const SizedBox(height: 2),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        (bandwidth.upload as double).toStringAsFixed(0),
                        style: TextStyle(fontSize: 24, fontWeight: FontWeight.w800, color: AppColors.info, height: 1),
                      ),
                      Padding(
                        padding: const EdgeInsets.only(bottom: 2),
                        child: Text(' Mbps', style: TextStyle(fontSize: 11, color: AppColors.n500)),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ── Quick actions — 3-column compact grid ───────────────────────────────────
class _QuickActionsSection extends StatelessWidget {
  final void Function(String) onAction;

  const _QuickActionsSection({required this.onAction});

  static const _actions = [
    (icon: Icons.cell_tower_rounded, label: 'Cek Sinyal', action: 'check_signal', primary: true),
    (icon: Icons.map_rounded, label: 'Peta Gangguan', action: 'view_issues', primary: false),
    (icon: Icons.confirmation_number_rounded, label: 'Tiket Saya', action: 'view_tickets', primary: false),
    (icon: Icons.bolt_rounded, label: 'Diagnostik', action: 'check_signal', primary: false),
    (icon: Icons.chat_rounded, label: 'Tanya Asisten', action: 'show_faq', primary: false),
    (icon: Icons.person_rounded, label: 'Profil', action: 'view_profile', primary: false),
  ];

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Aksi Cepat',
          style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: AppColors.n900),
        ),
        const SizedBox(height: 10),
        // 2 per row
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 3,
            mainAxisSpacing: 10,
            crossAxisSpacing: 10,
            childAspectRatio: 1.1,
          ),
          itemCount: _actions.length,
          itemBuilder: (ctx, i) {
            final a = _actions[i];
            return _QuickActionTile(
              icon: a.icon,
              label: a.label,
              action: a.action,
              primary: a.primary,
              onTap: () => onAction(a.action),
            );
          },
        ),
      ],
    );
  }
}

class _QuickActionTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final String action;
  final bool primary;
  final VoidCallback onTap;

  const _QuickActionTile({
    required this.icon,
    required this.label,
    required this.action,
    required this.primary,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: primary ? AppColors.primary.withAlpha(10) : AppColors.surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: primary ? AppColors.primary.withAlpha(60) : AppColors.border,
            width: primary ? 1.5 : 1,
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 22,
              color: primary ? AppColors.primary : AppColors.n600,
            ),
            const SizedBox(height: 6),
            Text(
              label,
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: primary ? AppColors.primary : AppColors.n700,
                height: 1.2,
              ),
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }
}
