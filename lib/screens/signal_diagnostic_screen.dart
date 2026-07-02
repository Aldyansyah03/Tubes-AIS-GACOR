import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:provider/provider.dart';
import '../data/mock_data.dart';
import '../providers/app_provider.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';
import '../widgets/app_widgets.dart';
import '../models/models.dart';

class SignalDiagnosticScreen extends StatefulWidget {
  const SignalDiagnosticScreen({super.key});

  @override
  State<SignalDiagnosticScreen> createState() => _SignalDiagnosticScreenState();
}

class _SignalDiagnosticScreenState extends State<SignalDiagnosticScreen> {
  bool _isRunning = false;
  DiagnosticResult? _result;

  void _runDiagnostic() async {
    final provider = context.read<AppProvider>();
    setState(() => _isRunning = true);
    await Future.delayed(const Duration(seconds: 3));
    if (!mounted) return;
    setState(() {
      _isRunning = false;
      _result = DiagnosticResult(
        id: 'DIAG-${DateTime.now().millisecondsSinceEpoch}',
        timestamp: DateTime.now(),
        duration: 12,
        metrics: mockNetworkHealth,
        issues: [
          const DiagnosticIssue(
            type: 'signal',
            severity: 'low',
            description: 'Sinyal sedikit di bawah optimal untuk 5G',
            possibleCauses: [
              'Jarak dari tower BTS terlalu jauh',
              'Obstruksi bangunan',
              'Interferensi frekuensi',
            ],
          ),
        ],
        recommendations: [
          'Pindah ke area yang lebih terbuka untuk sinyal lebih kuat',
          'Restart perangkat untuk menyegarkan koneksi jaringan',
          'Periksa apakah ada update software yang tersedia',
        ],
      );
    });

    await provider.runNetworkScan('diagnostic');
    final metrics = _result!.metrics;
    await provider.maybeCreateSignalTicket(
      rsrp: metrics.signalStrength.value,
      latency: metrics.latency.current.toDouble(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final network = mockNetworkHealth;
    final history = mockNetworkHistory;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Diagnostik Sinyal'),
        leading: BackButton(color: AppColors.ink),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Current signal card
            AppCard(
              child: Column(
                children: [
                  Row(
                    children: [
                      Container(
                        width: 52,
                        height: 52,
                        decoration: BoxDecoration(
                          color: AppColors.healthColor(network.overall).withValues(alpha: 0.12),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          Icons.cell_tower,
                          color: AppColors.healthColor(network.overall),
                          size: 26,
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '${network.signalStrength.technology} · ${formatSignalStrength(network.signalStrength.value)}',
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w700,
                                color: AppColors.gray900,
                              ),
                            ),
                            Text(
                              'Kualitas: ${healthLabel(network.signalStrength.quality)}',
                              style: TextStyle(fontSize: 13, color: AppColors.gray500),
                            ),
                          ],
                        ),
                      ),
                      SignalBars(
                        bars: network.signalStrength.bars,
                        quality: network.signalStrength.quality,
                        size: 28,
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: _InfoCell(
                          label: 'RSRP',
                          value: '${network.signalStrength.value} dBm',
                        ),
                      ),
                      Expanded(
                        child: _InfoCell(
                          label: 'Latency',
                          value: '${network.latency.current} ms',
                        ),
                      ),
                      Expanded(
                        child: _InfoCell(
                          label: 'Packet Loss',
                          value: '${network.packetLoss.percentage}%',
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            // Bandwidth
            AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Bandwidth',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: AppColors.gray900,
                    ),
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      Expanded(
                        child: _BandwidthGauge(
                          label: 'Download',
                          value: network.bandwidth.download,
                          max: 200,
                          status: network.bandwidth.status,
                          icon: Icons.download,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _BandwidthGauge(
                          label: 'Upload',
                          value: network.bandwidth.upload,
                          max: 100,
                          status: network.bandwidth.status,
                          icon: Icons.upload,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            // Signal history chart
            AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SectionHeader(
                    kicker: '6 jam terakhir',
                    title: 'Riwayat Sinyal',
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    height: 140,
                    child: LineChart(
                      LineChartData(
                        gridData: FlGridData(
                          show: true,
                          drawVerticalLine: false,
                          horizontalInterval: 10,
                          getDrawingHorizontalLine: (_) => const FlLine(
                            color: AppColors.border,
                            strokeWidth: 1,
                          ),
                        ),
                        titlesData: FlTitlesData(
                          show: true,
                          rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                          topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                          bottomTitles: AxisTitles(
                            sideTitles: SideTitles(
                              showTitles: true,
                              getTitlesWidget: (value, meta) {
                                final i = value.toInt();
                                if (i < 0 || i >= history.length) return const Text('');
                                return Text(
                                  '${6 - i}h',
                                  style: const TextStyle(fontSize: 10, color: AppColors.gray400),
                                );
                              },
                            ),
                          ),
                          leftTitles: AxisTitles(
                            sideTitles: SideTitles(
                              showTitles: true,
                              reservedSize: 36,
                              getTitlesWidget: (value, meta) {
                                return Text(
                                  '${value.toInt()}',
                                  style: const TextStyle(fontSize: 10, color: AppColors.gray400),
                                );
                              },
                            ),
                          ),
                        ),
                        borderData: FlBorderData(show: false),
                        minY: -100,
                        maxY: -60,
                        lineBarsData: [
                          LineChartBarData(
                            spots: history.asMap().entries.map((e) {
                              return FlSpot(e.key.toDouble(), e.value.signalStrength.toDouble());
                            }).toList(),
                            isCurved: true,
                            color: AppColors.primary,
                            barWidth: 2,
                            dotData: const FlDotData(show: false),
                            belowBarData: BarAreaData(
                              show: true,
                              color: AppColors.primary.withValues(alpha: 0.08),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            // Latency history
            AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SectionHeader(
                    kicker: '6 jam terakhir',
                    title: 'Riwayat Latency',
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    height: 120,
                    child: BarChart(
                      BarChartData(
                        gridData: const FlGridData(show: false),
                        titlesData: const FlTitlesData(show: false),
                        borderData: FlBorderData(show: false),
                        barGroups: history.asMap().entries.map((e) {
                          return BarChartGroupData(
                            x: e.key,
                            barRods: [
                              BarChartRodData(
                                toY: e.value.latency.toDouble(),
                                color: AppColors.info,
                                width: 14,
                                borderRadius: BorderRadius.circular(4),
                              ),
                            ],
                          );
                        }).toList(),
                      ),
                    ),
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Min: ${network.latency.min} ms',
                        style: const TextStyle(fontSize: 12, color: AppColors.gray400),
                      ),
                      Text(
                        'Avg: ${network.latency.average} ms',
                        style: const TextStyle(fontSize: 12, color: AppColors.gray400),
                      ),
                      Text(
                        'Max: ${network.latency.max} ms',
                        style: const TextStyle(fontSize: 12, color: AppColors.gray400),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            // Run diagnostic
            AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Diagnostik Menyeluruh',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: AppColors.gray900,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Jalankan pemeriksaan menyeluruh pada sinyal, latensi, packet loss, dan bandwidth.',
                    style: TextStyle(fontSize: 13, color: AppColors.gray500, height: 1.4),
                  ),
                  const SizedBox(height: 14),
                  if (_isRunning) ...[
                    const Row(
                      children: [
                        SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                            color: AppColors.primary,
                            strokeWidth: 2,
                          ),
                        ),
                        SizedBox(width: 10),
                        Text(
                          'Menjalankan diagnostik...',
                          style: TextStyle(fontSize: 14, color: AppColors.gray600),
                        ),
                      ],
                    ),
                  ] else ...[
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: _runDiagnostic,
                        icon: const Icon(Icons.play_circle_outline, size: 18),
                        label: const Text('Jalankan Diagnostik'),
                      ),
                    ),
                  ],
                  if (_result != null) ...[
                    const SizedBox(height: 16),
                    const Divider(),
                    const SizedBox(height: 12),
                    const Text(
                      'Hasil Diagnostik',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: AppColors.gray800,
                      ),
                    ),
                    const SizedBox(height: 10),
                    if (_result!.issues.isEmpty)
                      Row(
                        children: [
                          Icon(Icons.check_circle, color: AppColors.success, size: 16),
                          const SizedBox(width: 8),
                          const Text(
                            'Tidak ada masalah ditemukan',
                            style: TextStyle(color: AppColors.gray700),
                          ),
                        ],
                      )
                    else
                      ..._result!.issues.map((issue) => _IssueItem(issue: issue)),
                    const SizedBox(height: 12),
                    const Text(
                      'Rekomendasi',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: AppColors.gray700,
                      ),
                    ),
                    const SizedBox(height: 8),
                    ..._result!.recommendations.map(
                      (rec) => Padding(
                        padding: const EdgeInsets.only(bottom: 6),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Icon(Icons.lightbulb_outline, size: 14, color: AppColors.warning),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                rec,
                                style: TextStyle(fontSize: 13, color: AppColors.gray600, height: 1.4),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 80),
          ],
        ),
      ),
    );
  }
}

class _InfoCell extends StatelessWidget {
  final String label;
  final String value;

  const _InfoCell({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          label,
          style: const TextStyle(fontSize: 11, color: AppColors.gray400, fontWeight: FontWeight.w500),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: AppColors.gray800),
        ),
      ],
    );
  }
}

class _BandwidthGauge extends StatelessWidget {
  final String label;
  final double value;
  final double max;
  final String status;
  final IconData icon;

  const _BandwidthGauge({
    required this.label,
    required this.value,
    required this.max,
    required this.status,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    final color = AppColors.healthColor(status);
    final ratio = (value / max).clamp(0.0, 1.0);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, size: 14, color: color),
            const SizedBox(width: 4),
            Text(label, style: TextStyle(fontSize: 12, color: AppColors.gray500)),
          ],
        ),
        const SizedBox(height: 8),
        Text(
          formatBandwidth(value),
          style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: color),
        ),
        const SizedBox(height: 8),
        ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: LinearProgressIndicator(
            value: ratio,
            minHeight: 6,
            backgroundColor: AppColors.gray100,
            valueColor: AlwaysStoppedAnimation(color),
          ),
        ),
      ],
    );
  }
}

class _IssueItem extends StatelessWidget {
  final DiagnosticIssue issue;

  const _IssueItem({required this.issue});

  Color get _severityColor {
    switch (issue.severity) {
      case 'high': return AppColors.critical;
      case 'medium': return AppColors.poor;
      default: return AppColors.warning;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: _severityColor.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: _severityColor.withValues(alpha: 0.25)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.warning_amber, size: 14, color: _severityColor),
              const SizedBox(width: 6),
              StatusBadge(status: issue.severity, label: issue.severity.toUpperCase(), small: true),
            ],
          ),
          const SizedBox(height: 6),
          Text(issue.description, style: TextStyle(fontSize: 13, color: AppColors.gray700)),
          const SizedBox(height: 6),
          Text(
            'Kemungkinan penyebab:',
            style: TextStyle(fontSize: 11, color: AppColors.gray500, fontWeight: FontWeight.w600),
          ),
          ...issue.possibleCauses.map(
            (cause) => Text(
              '• $cause',
              style: TextStyle(fontSize: 12, color: AppColors.gray600),
            ),
          ),
        ],
      ),
    );
  }
}
