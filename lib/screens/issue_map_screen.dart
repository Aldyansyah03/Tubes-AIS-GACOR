// taste-skill v2: Single accent, no overlapping elements, clean spatial zones.
// Map — 70 area issues + 100 BTS towers, severity-colored markers, GPS pulse.
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
// CircleLayer & CircleMarker di-export dari flutter_map langsung
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';
import 'package:permission_handler/permission_handler.dart';
import '../data/mock_data.dart';
import '../models/models.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';

class IssueMapScreen extends StatefulWidget {
  const IssueMapScreen({super.key});

  @override
  State<IssueMapScreen> createState() => _IssueMapScreenState();
}

class _IssueMapScreenState extends State<IssueMapScreen>
    with SingleTickerProviderStateMixin {
  final MapController _mapController = MapController();
  AreaIssue? _selectedIssue;
  BtsTower? _selectedTower;
  String _layer = 'issues'; // 'issues' | 'towers'
  String _filter = 'all';
  Position? _userPosition;
  bool _loadingLocation = false;
  bool _locationDenied = false;
  late AnimationController _pulseController;
  StreamSubscription<Position>? _positionStream;

  static const _jakartaCenter = LatLng(-6.2146, 106.8451);
  static const _indonesiaCenter = LatLng(-2.5, 118.0);

  List<AreaIssue> get _filteredIssues {
    if (_filter == 'all') return mockAreaIssues;
    return mockAreaIssues.where((i) => i.status == _filter).toList();
  }

  List<BtsTower> get _filteredTowers {
    if (_filter == 'all') return mockBtsTowers;
    return mockBtsTowers.where((t) => _towerStatusKey(t.status) == _filter).toList();
  }

  /// Maps BTS status to a filter key so a single filter chip set can work.
  String _towerStatusKey(String status) {
    switch (status) {
      case 'operational':
        return 'operational';
      case 'degraded':
        return 'degraded';
      case 'maintenance':
        return 'maintenance';
      case 'offline':
        return 'offline';
      default:
        return 'operational';
    }
  }

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat();
    _initLocation();
  }

  @override
  void dispose() {
    _pulseController.dispose();
    _positionStream?.cancel();
    super.dispose();
  }

  Future<void> _initLocation() async {
    setState(() => _loadingLocation = true);
    try {
      final status = await Permission.location.request();
      if (!status.isGranted) {
        setState(() {
          _loadingLocation = false;
          _locationDenied = true;
        });
        return;
      }

      final serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        setState(() {
          _loadingLocation = false;
          _locationDenied = true;
        });
        return;
      }

      final pos = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          timeLimit: Duration(seconds: 10),
        ),
      );

      if (mounted) {
        setState(() {
          _userPosition = pos;
          _loadingLocation = false;
        });
        _mapController.move(LatLng(pos.latitude, pos.longitude), 13);
        _startLiveTracking();
      }
    } catch (_) {
      if (mounted) setState(() => _loadingLocation = false);
    }
  }

  void _startLiveTracking() {
    _positionStream = Geolocator.getPositionStream(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.high,
        distanceFilter: 20,
      ),
    ).listen((pos) {
      if (mounted) setState(() => _userPosition = pos);
    });
  }

  void _goToMyLocation() {
    if (_userPosition != null) {
      _mapController.move(
        LatLng(_userPosition!.latitude, _userPosition!.longitude),
        15,
      );
    } else {
      _initLocation();
    }
  }

  Color _severityColor(String severity) {
    switch (severity) {
      case 'critical':
        return AppColors.critical;
      case 'major':
        return AppColors.poor;
      case 'moderate':
        return AppColors.warning;
      default:
        return AppColors.info;
    }
  }

  Color _towerColor(String status) {
    switch (status) {
      case 'operational':
        return AppColors.success;
      case 'degraded':
        return AppColors.poor;
      case 'maintenance':
        return AppColors.warning;
      case 'offline':
        return AppColors.critical;
      default:
        return AppColors.n400;
    }
  }

  IconData _issueIcon(String type) {
    switch (type) {
      case 'tower_maintenance':
        return Icons.construction_rounded;
      case 'network_congestion':
        return Icons.traffic_rounded;
      case 'equipment_failure':
        return Icons.error_outline_rounded;
      case 'weather_related':
        return Icons.thunderstorm_rounded;
      case 'fiber_cut':
        return Icons.cable_rounded;
      case 'power_outage':
        return Icons.power_off_rounded;
      default:
        return Icons.warning_amber_rounded;
    }
  }

  String _signalStrengthLabel(Position? pos) {
    if (pos == null) return '—';
    final acc = pos.accuracy;
    if (acc < 10) return 'Sangat Kuat';
    if (acc < 30) return 'Kuat';
    if (acc < 60) return 'Sedang';
    return 'Lemah';
  }

  Color _signalColor(Position? pos) {
    if (pos == null) return AppColors.n400;
    final acc = pos.accuracy;
    if (acc < 10) return AppColors.excellent;
    if (acc < 30) return AppColors.good;
    if (acc < 60) return AppColors.fair;
    return AppColors.poor;
  }

  void _clearSelection() {
    setState(() {
      _selectedIssue = null;
      _selectedTower = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final activeIssues = mockAreaIssues.where((i) => i.status != 'resolved').length;
    final operationalTowers = mockBtsTowers.where((t) => t.status == 'operational').length;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Stack(
        children: [
          // ── Full-screen Map ──────────────────────────────────────────────
          FlutterMap(
            mapController: _mapController,
            options: MapOptions(
              initialCenter: _indonesiaCenter,
              initialZoom: 5,
              minZoom: 4,
              maxZoom: 18,
              onTap: (_, _) => _clearSelection(),
            ),
            children: [
              TileLayer(
                urlTemplate:
                    'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                userAgentPackageName: 'com.telkomsel.sinyalcare360',
                maxZoom: 19,
              ),
              // Issue circles (issues layer) — circle radius + icon center
              if (_layer == 'issues') ...[                
                // Circle layer — radius area
                CircleLayer(
                  circles: _filteredIssues.map((issue) {
                    final color = _severityColor(issue.severity);
                    return CircleMarker(
                      point: LatLng(issue.location.latitude, issue.location.longitude),
                      radius: issue.radius.toDouble(),
                      useRadiusInMeter: true,
                      color: color.withValues(alpha: 0.15),
                      borderColor: color.withValues(alpha: 0.5),
                      borderStrokeWidth: 2,
                    );
                  }).toList(),
                ),
                // Marker layer — icon center
                MarkerLayer(
                  markers: _filteredIssues.map((issue) {
                    // ignore: unused_local_variable
                    final isSelected = _selectedIssue?.id == issue.id;
                    final color = _severityColor(issue.severity);
                    return Marker(
                      point: LatLng(
                        issue.location.latitude,
                        issue.location.longitude,
                      ),
                      width: isSelected ? 52 : 40,
                      height: isSelected ? 52 : 40,
                      child: GestureDetector(
                        onTap: () {
                          setState(() => _selectedIssue = issue);
                          _mapController.move(
                            LatLng(issue.location.latitude, issue.location.longitude),
                            14,
                          );
                        },
                        child: Container(
                          width: isSelected ? 52 : 40,
                          height: isSelected ? 52 : 40,
                          decoration: BoxDecoration(
                            color: color,
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: Colors.white,
                              width: isSelected ? 3 : 2,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: color.withValues(alpha: isSelected ? 0.5 : 0.3),
                                blurRadius: isSelected ? 14 : 8,
                                spreadRadius: isSelected ? 2 : 0,
                              ),
                            ],
                          ),
                          child: Icon(
                            _issueIcon(issue.type),
                            color: Colors.white,
                            size: isSelected ? 22 : 17,
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ],
              // BTS tower markers (towers layer) — circle coverage + icon by status
              if (_layer == 'towers') ...[                
                // CircleLayer — coverage area for BTS with incident
                CircleLayer(
                  circles: _filteredTowers.where((t) => t.hasIncident).map((tower) {
                    final color = _towerColor(tower.status);
                    return CircleMarker(
                      point: LatLng(tower.location.latitude, tower.location.longitude),
                      radius: tower.coverageRadiusM.toDouble(),
                      useRadiusInMeter: true,
                      color: color.withValues(alpha: 0.1),
                      borderColor: color.withValues(alpha: 0.4),
                      borderStrokeWidth: 1.5,
                    );
                  }).toList(),
                ),
                // Marker layer — icon center
                MarkerLayer(
                  markers: _filteredTowers.map((tower) {
                    // ignore: unused_local_variable
                    final isSelected = _selectedTower?.id == tower.id;
                    final color = _towerColor(tower.status);
                    final hasIncident = tower.hasIncident;
                    return Marker(
                      point: LatLng(
                        tower.location.latitude,
                        tower.location.longitude,
                      ),
                      width: hasIncident ? 48 : 36,
                      height: hasIncident ? 48 : 36,
                      child: GestureDetector(
                        onTap: () {
                          setState(() => _selectedTower = tower);
                          _mapController.move(
                            LatLng(tower.location.latitude, tower.location.longitude),
                            13,
                          );
                        },
                        child: Container(
                          width: hasIncident ? 48 : 36,
                          height: hasIncident ? 48 : 36,
                          decoration: BoxDecoration(
                            color: hasIncident ? color : Colors.white,
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: color,
                              width: hasIncident ? 2.5 : 2,
                            ),
                            boxShadow: hasIncident
                                ? [
                                    BoxShadow(
                                      color: color.withValues(alpha: 0.4),
                                      blurRadius: 10,
                                      spreadRadius: 1,
                                    ),
                                  ]
                                : null,
                          ),
                          child: Icon(
                            hasIncident ? Icons.warning_amber_rounded : Icons.cell_tower_rounded,
                            color: hasIncident ? Colors.white : color,
                            size: hasIncident ? 20 : 16,
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ],
              // User location marker
              if (_userPosition != null)
                MarkerLayer(
                  markers: [
                    Marker(
                      point: LatLng(
                        _userPosition!.latitude,
                        _userPosition!.longitude,
                      ),
                      width: 56,
                      height: 56,
                      child: AnimatedBuilder(
                        animation: _pulseController,
                        builder: (_, child) {
                          final scale = 1.0 + 0.5 * _pulseController.value;
                          return Stack(
                            alignment: Alignment.center,
                            children: [
                              Transform.scale(
                                scale: scale,
                                child: Container(
                                  width: 44,
                                  height: 44,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: AppColors.info.withValues(
                                        alpha: 0.15 * (1 - _pulseController.value)),
                                  ),
                                ),
                              ),
                              Container(
                                width: 18,
                                height: 18,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: AppColors.info,
                                  border: Border.all(color: Colors.white, width: 3),
                                  boxShadow: [
                                    BoxShadow(
                                      color: AppColors.info.withValues(alpha: 0.4),
                                      blurRadius: 8,
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          );
                        },
                      ),
                    ),
                  ],
                ),
            ],
          ),

          // ── Top: title + layer switch + filter chips + stats ─────────────────
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: SafeArea(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                child: Column(
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 14, vertical: 10),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(12),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withValues(alpha: 0.1),
                                  blurRadius: 12,
                                  offset: const Offset(0, 2),
                                ),
                              ],
                            ),
                            child: Row(
                              children: [
                                Icon(
                                  _layer == 'issues'
                                      ? Icons.map_rounded
                                      : Icons.cell_tower_rounded,
                                  size: 16,
                                  color: AppColors.primary,
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    _layer == 'issues'
                                        ? 'Peta Gangguan Area'
                                        : 'Menara BTS Telkomsel',
                                    style: const TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.n900,
                                    ),
                                  ),
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 8, vertical: 3),
                                  decoration: BoxDecoration(
                                    color: AppColors.primary.withValues(alpha: 0.1),
                                    borderRadius: BorderRadius.circular(99),
                                  ),
                                  child: Text(
                                    _layer == 'issues'
                                        ? '$activeIssues aktif'
                                        : '$operationalTowers online',
                                    style: const TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w600,
                                      color: AppColors.primary,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    // Layer toggle
                    Row(
                      children: [
                        _LayerToggle(
                          label: 'Gangguan',
                          icon: Icons.warning_amber_rounded,
                          active: _layer == 'issues',
                          onTap: () => setState(() {
                            _layer = 'issues';
                            _filter = 'all';
                            _clearSelection();
                            _mapController.move(_jakartaCenter, 10);
                          }),
                        ),
                        const SizedBox(width: 8),
                        _LayerToggle(
                          label: 'Menara BTS',
                          icon: Icons.cell_tower_rounded,
                          active: _layer == 'towers',
                          onTap: () => setState(() {
                            _layer = 'towers';
                            _filter = 'all';
                            _clearSelection();
                            _mapController.move(_indonesiaCenter, 5);
                          }),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    // Filter chips — right below the layer toggles
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: _layer == 'issues'
                            ? _issueFilterChips()
                            : _towerFilterChips(),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),

          // ── Right-side controls ──────────────────────────────────────────
          Positioned(
            right: 12,
            bottom: _selectedIssue != null || _selectedTower != null ? 340 : 140,
            child: Column(
              children: [
                _MapButton(
                  icon: Icons.add_rounded,
                  onTap: () {
                    final zoom = _mapController.camera.zoom;
                    _mapController.move(_mapController.camera.center, zoom + 1);
                  },
                ),
                const SizedBox(height: 8),
                _MapButton(
                  icon: Icons.remove_rounded,
                  onTap: () {
                    final zoom = _mapController.camera.zoom;
                    _mapController.move(_mapController.camera.center, zoom - 1);
                  },
                ),
                const SizedBox(height: 8),
                _MapButton(
                  icon: _loadingLocation
                      ? Icons.hourglass_empty_rounded
                      : Icons.my_location_rounded,
                  color: _userPosition != null ? AppColors.info : AppColors.n600,
                  onTap: _goToMyLocation,
                ),
              ],
            ),
          ),

          // ── Signal status card (bottom-left) ────────────────────────────
          if (_selectedIssue == null && _selectedTower == null)
            Positioned(
              bottom: 24,
              left: 12,
              right: 72,
              child: _SignalStatusCard(
                position: _userPosition,
                loading: _loadingLocation,
                denied: _locationDenied,
                signalLabel: _signalStrengthLabel(_userPosition),
                signalColor: _signalColor(_userPosition),
                onRetry: _initLocation,
              ),
            ),

          // ── Selected issue bottom card ──────────────────────────────────
          if (_selectedIssue != null)
            Positioned(
              bottom: 0,
              left: 0,
              right: 0,
              child: _IssueBottomCard(
                issue: _selectedIssue!,
                severityColor: _severityColor(_selectedIssue!.severity),
                issueIcon: _issueIcon(_selectedIssue!.type),
                onClose: _clearSelection,
              ),
            ),

          // ── Selected tower bottom card ──────────────────────────────────
          if (_selectedTower != null)
            Positioned(
              bottom: 0,
              left: 0,
              right: 0,
              child: _TowerBottomCard(
                tower: _selectedTower!,
                color: _towerColor(_selectedTower!.status),
                onClose: _clearSelection,
              ),
            ),

          // ── Legend ───────────────────────────────────────────────────────
          Positioned(
            left: 12,
            bottom: _selectedIssue != null || _selectedTower != null ? 340 : 140,
            child: _layer == 'issues' ? _issuesLegend() : _towersLegend(),
          ),
        ],
      ),
    );
  }

  // ── Filter chip builders ────────────────────────────────────────────────────
  List<Widget> _issueFilterChips() {
    return [
      _FilterPill(label: 'Semua', count: mockAreaIssues.length, active: _filter == 'all', onTap: () => setState(() => _filter = 'all')),
      const SizedBox(width: 6),
      _FilterPill(label: 'Dalam Proses', count: mockAreaIssues.where((i) => i.status == 'in_progress').length, color: AppColors.poor, active: _filter == 'in_progress', onTap: () => setState(() => _filter = 'in_progress')),
      const SizedBox(width: 6),
      _FilterPill(label: 'Monitoring', count: mockAreaIssues.where((i) => i.status == 'monitoring').length, color: AppColors.warning, active: _filter == 'monitoring', onTap: () => setState(() => _filter = 'monitoring')),
      const SizedBox(width: 6),
      _FilterPill(label: 'Selesai', count: mockAreaIssues.where((i) => i.status == 'resolved').length, color: AppColors.success, active: _filter == 'resolved', onTap: () => setState(() => _filter = 'resolved')),
    ];
  }

  List<Widget> _towerFilterChips() {
    return [
      _FilterPill(label: 'Semua', count: mockBtsTowers.length, active: _filter == 'all', onTap: () => setState(() => _filter = 'all')),
      const SizedBox(width: 6),
      _FilterPill(label: 'Operasional', count: mockBtsTowers.where((t) => t.status == 'operational').length, color: AppColors.success, active: _filter == 'operational', onTap: () => setState(() => _filter = 'operational')),
      const SizedBox(width: 6),
      _FilterPill(label: 'Degrade', count: mockBtsTowers.where((t) => t.status == 'degraded').length, color: AppColors.poor, active: _filter == 'degraded', onTap: () => setState(() => _filter = 'degraded')),
      const SizedBox(width: 6),
      _FilterPill(label: 'Maintenance', count: mockBtsTowers.where((t) => t.status == 'maintenance').length, color: AppColors.warning, active: _filter == 'maintenance', onTap: () => setState(() => _filter = 'maintenance')),
      const SizedBox(width: 6),
      _FilterPill(label: 'Offline', count: mockBtsTowers.where((t) => t.status == 'offline').length, color: AppColors.critical, active: _filter == 'offline', onTap: () => setState(() => _filter = 'offline')),
    ];
  }

  Widget _issuesLegend() {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.08), blurRadius: 10)],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _LegendRow(color: AppColors.critical, label: 'Kritis'),
          _LegendRow(color: AppColors.poor, label: 'Besar'),
          _LegendRow(color: AppColors.warning, label: 'Sedang'),
          _LegendRow(color: AppColors.info, label: 'Ringan'),
          const SizedBox(height: 6),
          const Divider(height: 1),
          const SizedBox(height: 6),
          _LegendRow(color: AppColors.info, label: 'Lokasi Saya', dot: true),
        ],
      ),
    );
  }

  Widget _towersLegend() {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.08), blurRadius: 10)],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _LegendRow(color: AppColors.success, label: 'Operasional'),
          _LegendRow(color: AppColors.poor, label: 'Degrade'),
          _LegendRow(color: AppColors.warning, label: 'Maintenance'),
          _LegendRow(color: AppColors.critical, label: 'Offline'),
        ],
      ),
    );
  }
}

// ── Layer Toggle ──────────────────────────────────────────────────────────────
class _LayerToggle extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool active;
  final VoidCallback onTap;

  const _LayerToggle({
    required this.label,
    required this.icon,
    required this.active,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: active ? AppColors.primary : Colors.white,
          borderRadius: BorderRadius.circular(99),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.08),
              blurRadius: 8,
              offset: const Offset(0, 1),
            ),
          ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 14, color: active ? Colors.white : AppColors.n600),
            const SizedBox(width: 6),
            Text(
              label,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: active ? Colors.white : AppColors.n600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Map Control Button ─────────────────────────────────────────────────────────
class _MapButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  final Color? color;

  const _MapButton({required this.icon, required this.onTap, this.color});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 44,
        height: 44,
        decoration: BoxDecoration(
          color: Colors.white,
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.1),
              blurRadius: 10,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Icon(icon, size: 20, color: color ?? AppColors.n700),
      ),
    );
  }
}

// ── Filter Pill ────────────────────────────────────────────────────────────────
class _FilterPill extends StatelessWidget {
  final String label;
  final int count;
  final bool active;
  final Color? color;
  final VoidCallback onTap;

  const _FilterPill({
    required this.label,
    required this.count,
    required this.active,
    required this.onTap,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    final accent = color ?? AppColors.primary;
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
        decoration: BoxDecoration(
          color: active ? accent : Colors.white,
          borderRadius: BorderRadius.circular(99),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.08),
              blurRadius: 8,
              offset: const Offset(0, 1),
            ),
          ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              label,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: active ? Colors.white : AppColors.n600,
              ),
            ),
            const SizedBox(width: 5),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
              decoration: BoxDecoration(
                color: active
                    ? Colors.white.withValues(alpha: 0.25)
                    : accent.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(99),
              ),
              child: Text(
                '$count',
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                  color: active ? Colors.white : accent,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Legend Row ─────────────────────────────────────────────────────────────────
class _LegendRow extends StatelessWidget {
  final Color color;
  final String label;
  final bool dot;

  const _LegendRow({required this.color, required this.label, this.dot = false});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 5),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          dot
              ? Container(
                  width: 10,
                  height: 10,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: color,
                    border: Border.all(color: Colors.white, width: 2),
                    boxShadow: [BoxShadow(color: color.withValues(alpha: 0.4), blurRadius: 4)],
                  ),
                )
              : Container(
                  width: 10,
                  height: 10,
                  decoration: BoxDecoration(shape: BoxShape.circle, color: color),
                ),
          const SizedBox(width: 6),
          Text(label, style: const TextStyle(fontSize: 11, color: AppColors.n600)),
        ],
      ),
    );
  }
}

// ── Signal Status Card ─────────────────────────────────────────────────────────
class _SignalStatusCard extends StatelessWidget {
  final Position? position;
  final bool loading;
  final bool denied;
  final String signalLabel;
  final Color signalColor;
  final VoidCallback onRetry;

  const _SignalStatusCard({
    required this.position,
    required this.loading,
    required this.denied,
    required this.signalLabel,
    required this.signalColor,
    required this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.1),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: loading
          ? const Row(
              children: [
                SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.info),
                ),
                SizedBox(width: 10),
                Text('Mendeteksi lokasi...', style: TextStyle(fontSize: 12, color: AppColors.n500)),
              ],
            )
          : denied
              ? Row(
                  children: [
                    const Icon(Icons.location_off_rounded, size: 16, color: AppColors.warning),
                    const SizedBox(width: 8),
                    const Expanded(
                      child: Text('Izin lokasi ditolak', style: TextStyle(fontSize: 12, color: AppColors.n600)),
                    ),
                    GestureDetector(
                      onTap: onRetry,
                      child: const Text('Izinkan',
                          style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.primary)),
                    ),
                  ],
                )
              : position == null
                  ? Row(
                      children: [
                        const Icon(Icons.location_searching_rounded, size: 16, color: AppColors.n400),
                        const SizedBox(width: 8),
                        const Expanded(
                          child: Text('Lokasi tidak tersedia', style: TextStyle(fontSize: 12, color: AppColors.n500)),
                        ),
                        GestureDetector(
                          onTap: onRetry,
                          child: const Text('Coba Lagi',
                              style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.primary)),
                        ),
                      ],
                    )
                  : Row(
                      children: [
                        Container(
                          width: 36,
                          height: 36,
                          decoration: BoxDecoration(
                            color: signalColor.withValues(alpha: 0.1),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(Icons.cell_tower_rounded, size: 18, color: signalColor),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Sinyal di Lokasi Anda', style: TextStyle(fontSize: 11, color: AppColors.n400)),
                              Text(signalLabel,
                                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: signalColor)),
                            ],
                          ),
                        ),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text('±${position!.accuracy.toStringAsFixed(0)}m',
                                style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: AppColors.n500)),
                            Text('Akurasi GPS', style: TextStyle(fontSize: 10, color: AppColors.n400)),
                          ],
                        ),
                      ],
                    ),
    );
  }
}

// ── Issue Bottom Card ──────────────────────────────────────────────────────────
class _IssueBottomCard extends StatelessWidget {
  final AreaIssue issue;
  final Color severityColor;
  final IconData issueIcon;
  final VoidCallback onClose;

  const _IssueBottomCard({
    required this.issue,
    required this.severityColor,
    required this.issueIcon,
    required this.onClose,
  });

  String get _statusLabel {
    switch (issue.status) {
      case 'in_progress':
        return 'Dalam Proses';
      case 'monitoring':
        return 'Monitoring';
      case 'resolved':
        return 'Selesai';
      default:
        return issue.status;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        boxShadow: [BoxShadow(color: Color(0x20000000), blurRadius: 24, offset: Offset(0, -4))],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            margin: const EdgeInsets.only(top: 10),
            width: 36,
            height: 4,
            decoration: BoxDecoration(color: AppColors.n200, borderRadius: BorderRadius.circular(2)),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: severityColor.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(issueIcon, size: 22, color: severityColor),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(issue.title,
                              style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: AppColors.n900)),
                          const SizedBox(height: 2),
                          Row(
                            children: [
                              Icon(Icons.location_on_rounded, size: 12, color: AppColors.n400),
                              const SizedBox(width: 3),
                              Expanded(
                                child: Text(issue.address,
                                    style: const TextStyle(fontSize: 12, color: AppColors.n400),
                                    overflow: TextOverflow.ellipsis),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    GestureDetector(
                      onTap: onClose,
                      child: Container(
                        width: 32,
                        height: 32,
                        decoration: BoxDecoration(color: AppColors.n100, shape: BoxShape.circle),
                        child: const Icon(Icons.close_rounded, size: 16, color: AppColors.n600),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    _StatChip(icon: Icons.people_rounded, label: '${issue.affectedUsers} Terdampak', color: AppColors.n600),
                    const SizedBox(width: 8),
                    _StatChip(icon: Icons.radar_rounded, label: '${issue.radius}m radius', color: AppColors.n600),
                    const SizedBox(width: 8),
                    _StatChip(icon: Icons.circle_rounded, label: _statusLabel, color: severityColor, filled: true),
                  ],
                ),
                const SizedBox(height: 12),
                Text(issue.description,
                    style: const TextStyle(fontSize: 13, color: AppColors.n500, height: 1.5)),
                if (issue.estimatedResolution != null) ...[
                  const SizedBox(height: 10),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    decoration: BoxDecoration(
                      color: AppColors.warning.withValues(alpha: 0.08),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: AppColors.warning.withValues(alpha: 0.2)),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.schedule_rounded, size: 14, color: AppColors.warning),
                        const SizedBox(width: 8),
                        Text('Estimasi selesai: ${formatDateTime(issue.estimatedResolution!)}',
                            style: const TextStyle(fontSize: 12, color: AppColors.warning, fontWeight: FontWeight.w600)),
                      ],
                    ),
                  ),
                ],
                if (issue.updates.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  const Divider(height: 1),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Container(
                        width: 6,
                        height: 6,
                        margin: const EdgeInsets.only(top: 1),
                        decoration: BoxDecoration(color: severityColor, shape: BoxShape.circle),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(issue.updates.last.message,
                            style: const TextStyle(fontSize: 12, color: AppColors.n600)),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Padding(
                    padding: const EdgeInsets.only(left: 14),
                    child: Text('${issue.updates.last.author} · ${formatRelativeTime(issue.updates.last.timestamp)}',
                        style: const TextStyle(fontSize: 11, color: AppColors.n400)),
                  ),
                ],
                const SizedBox(height: 20),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ── Tower Bottom Card ──────────────────────────────────────────────────────────
class _TowerBottomCard extends StatelessWidget {
  final BtsTower tower;
  final Color color;
  final VoidCallback onClose;

  const _TowerBottomCard({required this.tower, required this.color, required this.onClose});

  String get _statusLabel {
    switch (tower.status) {
      case 'operational':
        return 'Operasional';
      case 'degraded':
        return 'Degrade';
      case 'maintenance':
        return 'Pemeliharaan';
      case 'offline':
        return 'Offline';
      default:
        return tower.status;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        boxShadow: [BoxShadow(color: Color(0x20000000), blurRadius: 24, offset: Offset(0, -4))],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            margin: const EdgeInsets.only(top: 10),
            width: 36,
            height: 4,
            decoration: BoxDecoration(color: AppColors.n200, borderRadius: BorderRadius.circular(2)),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: color.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(Icons.cell_tower_rounded, size: 22, color: color),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(tower.name,
                              style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: AppColors.n900)),
                          const SizedBox(height: 2),
                          Text('${tower.siteId} · ${tower.city}, ${tower.province}',
                              style: const TextStyle(fontSize: 12, color: AppColors.n400)),
                        ],
                      ),
                    ),
                    GestureDetector(
                      onTap: onClose,
                      child: Container(
                        width: 32,
                        height: 32,
                        decoration: BoxDecoration(color: AppColors.n100, shape: BoxShape.circle),
                        child: const Icon(Icons.close_rounded, size: 16, color: AppColors.n600),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    _StatChip(icon: Icons.wifi_rounded, label: tower.technology, color: AppColors.n600),
                    const SizedBox(width: 8),
                    _StatChip(
                        icon: Icons.circle_rounded, label: _statusLabel, color: color, filled: true),
                    const SizedBox(width: 8),
                    _StatChip(
                        icon: Icons.radar_rounded,
                        label: '${(tower.coverageRadiusM / 1000).toStringAsFixed(1)} km',
                        color: AppColors.n600),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _StatChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final bool filled;

  const _StatChip({required this.icon, required this.label, required this.color, this.filled = false});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
      decoration: BoxDecoration(
        color: filled ? color.withValues(alpha: 0.1) : AppColors.n50,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: filled ? color.withValues(alpha: 0.25) : AppColors.border),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12, color: filled ? color : AppColors.n400),
          const SizedBox(width: 4),
          Text(label,
              style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: filled ? color : AppColors.n600)),
        ],
      ),
    );
  }
}
