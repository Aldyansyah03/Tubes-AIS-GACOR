import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import '../providers/app_provider.dart';
import '../data/mock_data.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';
import '../widgets/app_widgets.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  bool _notifications = true;

  @override
  void initState() {
    super.initState();
    _notifications = mockCustomer.preferences.notifications;
  }

  void _showInfo(BuildContext context, String title, String body) {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
        content: Text(body, style: const TextStyle(fontSize: 13, color: AppColors.n500, height: 1.5)),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Tutup'),
          ),
        ],
      ),
    );
  }

  void _showSnackBar(BuildContext context, String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), behavior: SnackBarBehavior.floating),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AppProvider>();
    final user = provider.user;
    final customer = mockCustomer;
    final wallet = provider.rewardWallet;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Profil Saya'),
        leading: BackButton(color: AppColors.ink),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Profile header
            AppCard(
              child: Column(
                children: [
                  Row(
                    children: [
                      Container(
                        width: 64,
                        height: 64,
                        decoration: const BoxDecoration(
                          color: AppColors.ink,
                          shape: BoxShape.circle,
                        ),
                        child: Center(
                          child: Text(
                            (user?.name ?? customer.name).substring(0, 1).toUpperCase(),
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 28,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              user?.name ?? customer.name,
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w700,
                                color: AppColors.gray900,
                              ),
                            ),
                            Text(
                              user?.phoneNumber ?? customer.phoneNumber,
                              style: TextStyle(fontSize: 14, color: AppColors.gray500),
                            ),
                            const SizedBox(height: 4),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                              decoration: BoxDecoration(
                                color: AppColors.primary.withValues(alpha: 0.1),
                                borderRadius: BorderRadius.circular(999),
                                border: Border.all(color: AppColors.primary.withValues(alpha: 0.3)),
                              ),
                              child: Text(
                                user?.planName ?? customer.serviceType,
                                style: const TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.primary,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  const Divider(),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: _ProfileStat(
                          label: 'Bergabung',
                          value: formatDate(customer.registrationDate),
                        ),
                      ),
                      Expanded(
                        child: _ProfileStat(
                          label: 'No. Rekening',
                          value: customer.accountNumber,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            // Reward wallet
            AppCard(
              color: const Color(0xFF0A1628),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.card_giftcard, color: AppColors.warning, size: 20),
                      const SizedBox(width: 8),
                      Text(
                        'REWARD WALLET',
                        style: TextStyle(
                          color: AppColors.gray400,
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          letterSpacing: 0.8,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: _WalletStat(
                          label: 'Saldo Saat Ini',
                          value: '${wallet.balanceMb} MB',
                          color: AppColors.success,
                        ),
                      ),
                      Expanded(
                        child: _WalletStat(
                          label: 'Total Diperoleh',
                          value: '${wallet.lifetimeEarnedMb} MB',
                          color: AppColors.info,
                        ),
                      ),
                      Expanded(
                        child: _WalletStat(
                          label: 'Streak',
                          value: '${wallet.streakDays} hari',
                          color: AppColors.warning,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      Icon(Icons.calendar_month_rounded, size: 12, color: AppColors.gray500),
                      const SizedBox(width: 5),
                      Text(
                        'Bonus bulan ini',
                        style: TextStyle(
                          color: AppColors.gray500,
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const Spacer(),
                      Text(
                        '${(provider.monthEarnedMb / 1024).toStringAsFixed(2)} / ${(provider.monthlyCapMb / 1024).toStringAsFixed(0)} GB',
                        style: TextStyle(
                          color: Colors.white,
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
                      value: provider.monthlyProgress,
                      minHeight: 6,
                      backgroundColor: AppColors.gray700,
                      valueColor: const AlwaysStoppedAnimation(AppColors.success),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    provider.monthlyCapReached
                        ? 'Cap bulanan tercapai — scan lanjutan tanpa bonus'
                        : 'Scan otomatis aktif tiap 30 menit, kuota masuk otomatis',
                    style: TextStyle(fontSize: 11, color: AppColors.gray400),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            // Address
            AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Alamat Terdaftar',
                    style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: AppColors.gray800),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(Icons.location_on_outlined, size: 18, color: AppColors.primary),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          '${customer.address.street}\n${customer.address.city}, ${customer.address.province} ${customer.address.postalCode}',
                          style: TextStyle(fontSize: 14, color: AppColors.gray700, height: 1.5),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            // Consent preferences
            AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Program Analitik & Reward',
                    style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: AppColors.gray800),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'Anda telah menyetujui pengumpulan data teknis (IP, lokasi, '
                    'sinyal, latency, info perangkat) untuk analitik kualitas '
                    'jaringan Telkomsel. Data dianonimkan.',
                    style: TextStyle(fontSize: 12.5, color: AppColors.gray500, height: 1.5),
                  ),
                  const SizedBox(height: 12),
                  _ConsentDisplayRow(
                    label: 'Status Consent',
                    enabled: provider.consentAccepted,
                    required: true,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            // Analytics summary
            AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Kontribusi Analitik',
                    style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: AppColors.gray800),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: _AnalyticStat(
                          label: 'Total Scan',
                          value: '${provider.analyticsSamples.length}',
                          icon: Icons.analytics_outlined,
                          color: AppColors.info,
                        ),
                      ),
                      Expanded(
                        child: _AnalyticStat(
                          label: 'Reward',
                          value: '${wallet.lifetimeEarnedMb} MB',
                          icon: Icons.card_giftcard,
                          color: AppColors.success,
                        ),
                      ),
                      Expanded(
                        child: _AnalyticStat(
                          label: 'Streak',
                          value: '${wallet.streakDays}d',
                          icon: Icons.local_fire_department,
                          color: AppColors.warning,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            // Settings & actions
            AppCard(
              child: Column(
                children: [
                  _ActionRow(
                    icon: Icons.notifications_outlined,
                    label: 'Notifikasi',
                    trailing: Switch(
                      value: _notifications,
                      onChanged: (v) {
                        setState(() => _notifications = v);
                        _showSnackBar(context, v ? 'Notifikasi diaktifkan' : 'Notifikasi dinonaktifkan');
                      },
                      activeTrackColor: AppColors.primary.withValues(alpha: 0.4),
                      activeThumbColor: AppColors.primary,
                      thumbColor: WidgetStateProperty.resolveWith(
                        (s) => s.contains(WidgetState.selected) ? Colors.white : AppColors.n200,
                      ),
                    ),
                  ),
                  const Divider(height: 1),
                  _ActionRow(
                    icon: Icons.sync_rounded,
                    label: 'Scan Otomatis Background',
                    trailingText: provider.autoScanRunning ? 'Aktif' : 'Menunggu',
                    onTap: () => _showSnackBar(context,
                        provider.autoScanRunning
                            ? 'Auto-scan berjalan tiap 30 menit'
                            : 'Auto-scan akan aktif setelah login'),
                  ),
                  const Divider(height: 1),
                  _ActionRow(
                    icon: Icons.language,
                    label: 'Bahasa',
                    trailingText: customer.preferences.language == 'id' ? 'Indonesia' : 'English',
                    onTap: () => _showSnackBar(context, 'Pilihan bahasa segera hadir'),
                  ),
                  const Divider(height: 1),
                  _ActionRow(
                    icon: Icons.shield_outlined,
                    label: 'Kebijakan Privasi',
                    onTap: () => _showInfo(
                      context,
                      'Kebijakan Privasi',
                      'SinyalCare 360 hanya mengumpulkan data teknis jaringan (IP, lokasi perkiraan, '
                          'sinyal, latency) dengan izin Anda untuk analitik kualitas layanan. '
                          'Data dianonimkan dan consent dapat dicabut kapan saja.',
                    ),
                  ),
                  const Divider(height: 1),
                  _ActionRow(
                    icon: Icons.help_outline,
                    label: 'Bantuan & FAQ',
                    onTap: () => context.push('/assistant'),
                  ),
                  const Divider(height: 1),
                  _ActionRow(
                    icon: Icons.info_outline,
                    label: 'Tentang Aplikasi',
                    trailingText: 'v1.0.0',
                    onTap: () => showAboutDialog(
                      context: context,
                      applicationName: 'SinyalCare 360',
                      applicationVersion: '1.0.0',
                      applicationLegalese: '© 2026 SinyalCare 360 — Network Assurance',
                      children: [
                        const SizedBox(height: 12),
                        const Text(
                          'Aplikasi pelaporan kualitas jaringan Telkomsel dengan reward kuota.',
                          style: TextStyle(fontSize: 12, color: Colors.black54),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: () => provider.logout(),
                icon: const Icon(Icons.logout, color: AppColors.critical),
                label: const Text('Keluar', style: TextStyle(color: AppColors.critical)),
                style: OutlinedButton.styleFrom(
                  side: const BorderSide(color: AppColors.critical),
                  padding: const EdgeInsets.symmetric(vertical: 12),
                ),
              ),
            ),
            const SizedBox(height: 12),
            const Center(
              child: Text(
                'SinyalCare 360 · v1.0.0',
                style: TextStyle(fontSize: 11, color: AppColors.n400),
              ),
            ),
            const SizedBox(height: 80),
          ],
        ),
      ),
    );
  }
}

class _ProfileStat extends StatelessWidget {
  final String label;
  final String value;

  const _ProfileStat({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: TextStyle(fontSize: 11, color: AppColors.gray400)),
        Text(value, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.gray800)),
      ],
    );
  }
}

class _WalletStat extends StatelessWidget {
  final String label;
  final String value;
  final Color color;

  const _WalletStat({required this.label, required this.value, required this.color});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: TextStyle(fontSize: 10, color: AppColors.gray400)),
        const SizedBox(height: 4),
        Text(
          value,
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: color),
        ),
      ],
    );
  }
}

class _ConsentDisplayRow extends StatelessWidget {
  final String label;
  final bool enabled;
  final bool required;

  const _ConsentDisplayRow({required this.label, required this.enabled, this.required = false});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Icon(
            enabled ? Icons.check_circle : Icons.cancel,
            size: 16,
            color: enabled ? AppColors.success : AppColors.gray300,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              label + (required ? ' *' : ''),
              style: TextStyle(
                fontSize: 13,
                color: enabled ? AppColors.gray700 : AppColors.gray400,
              ),
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
            decoration: BoxDecoration(
              color: enabled ? AppColors.success.withValues(alpha: 0.1) : AppColors.gray100,
              borderRadius: BorderRadius.circular(4),
            ),
            child: Text(
              enabled ? 'Aktif' : 'Nonaktif',
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: enabled ? AppColors.success : AppColors.gray400,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _AnalyticStat extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color color;

  const _AnalyticStat({required this.label, required this.value, required this.icon, required this.color});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Icon(icon, color: color, size: 20),
        const SizedBox(height: 4),
        Text(value, style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: color)),
        Text(label, style: TextStyle(fontSize: 11, color: AppColors.gray400)),
      ],
    );
  }
}

class _ActionRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final Widget? trailing;
  final String? trailingText;
  final VoidCallback? onTap;

  const _ActionRow({
    required this.icon,
    required this.label,
    this.trailing,
    this.trailingText,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 2),
        child: Row(
          children: [
            Icon(icon, size: 20, color: AppColors.gray500),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                label,
                style: const TextStyle(fontSize: 14, color: AppColors.gray700, fontWeight: FontWeight.w500),
              ),
            ),
            if (trailing != null) trailing!
            else if (trailingText != null)
              Text(trailingText!, style: TextStyle(fontSize: 13, color: AppColors.gray400))
            else if (onTap != null)
              Icon(Icons.chevron_right, size: 18, color: AppColors.gray400),
          ],
        ),
      ),
    );
  }
}
