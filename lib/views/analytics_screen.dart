import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../models/historical_point.dart';
import '../services/greenhouse_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/greenhouse_app_bar.dart';
import '../widgets/fl_telemetry_chart.dart';

class AnalyticsScreen extends StatefulWidget {
  final VoidCallback? onOpenNotifications;

  const AnalyticsScreen({super.key, this.onOpenNotifications});

  @override
  State<AnalyticsScreen> createState() => _AnalyticsScreenState();
}

class _AnalyticsScreenState extends State<AnalyticsScreen> {
  int _selectedPeriod = 1; // 1 for 24h, 7 for 7 days
  bool _useLineChart = true; // FlChart LineChart vs Bar view
  List<HistoricalTelemetryPoint>? _remoteHistory;
  String? _loadedForGreenhouse;

  // Mock historical points for soil moisture (7 days)
  final List<double> _soil7Days = [52.0, 22.0, 42.0, 68.0, 54.0, 45.0, 46.0];

  // Mock historical points for air temperature (7 days)
  final List<double> _temp7Days = [22.4, 25.1, 28.6, 32.2, 23.5, 24.0, 24.2];

  // 24 hour points
  final List<double> _soil24h = [46.0, 45.2, 44.1, 41.5, 58.0, 54.2, 51.0];
  final List<double> _temp24h = [17.5, 16.8, 20.4, 26.8, 25.2, 21.0, 19.3];
  final List<String> _hours24 = [
    '00:00',
    '04:00',
    '08:00',
    '12:00',
    '16:00',
    '20:00',
    '24:00'
  ];

  Future<void> _loadRemoteHistory(GreenhouseProvider provider) async {
    if (provider.supabaseService.isMockMode) return;
    final request = _loadedForGreenhouse;
    final points =
        await provider.telemetryService.fetchHistory(days: _selectedPeriod);
    if (!mounted || request != _loadedForGreenhouse) return;
    setState(() {
      _remoteHistory = points;
    });
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<GreenhouseProvider>();
    final l10n = provider.l10n;
    final isLive = !provider.supabaseService.isMockMode;
    final activeGh = provider.supabaseService.activeGreenhouseId;
    if (!provider.supabaseService.isMockMode &&
        _loadedForGreenhouse != '$activeGh:$_selectedPeriod') {
      _loadedForGreenhouse = '$activeGh:$_selectedPeriod';
      _remoteHistory = null;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _loadRemoteHistory(provider);
      });
    }

    final useRemote = isLive && _remoteHistory?.isNotEmpty == true;
    final lowest = useRemote
        ? _remoteHistory!
            .reduce((a, b) => a.soilMoisture <= b.soilMoisture ? a : b)
        : null;

    final soilValues = useRemote
        ? _remoteHistory!.map((p) => p.soilMoisture).toList()
        : (_selectedPeriod == 7 ? _soil7Days : _soil24h);
    final tempValues = useRemote
        ? _remoteHistory!.map((p) => p.airTemp).toList()
        : (_selectedPeriod == 7 ? _temp7Days : _temp24h);
    final labels = useRemote
        ? _remoteHistory!
            .map((p) => _selectedPeriod == 7
                ? DateFormat('dd/MM').format(p.timestamp.toLocal())
                : DateFormat('HH:mm').format(p.timestamp.toLocal()))
            .toList()
        : (_selectedPeriod == 7
            ? l10n.tr('weekdays_short').split(' ')
            : _hours24);

    final settings = provider.settings;
    final tempUnit = settings.tempUnit;
    final displayedTempValues =
        tempValues.map(settings.displayTemp).toList();
    final displayedMaxTemp = settings.displayTemp(settings.maxAirTemp);
    final tempChartTitle =
        l10n.tr('chart_temp_title').replaceAll('°C', tempUnit);

    return Scaffold(
      backgroundColor: AppTheme.surfaceLight,
      appBar: GreenhouseAppBar(
        title: l10n.tr('analytics_title'),
        provider: provider,
        onOpenNotifications: widget.onOpenNotifications,
        actions: [
          IconButton(
            tooltip:
                _useLineChart ? l10n.tr('show_bars') : l10n.tr('show_lines'),
            icon: Icon(
              _useLineChart
                  ? Icons.bar_chart_rounded
                  : Icons.show_chart_rounded,
              color: Colors.white,
            ),
            onPressed: () {
              setState(() {
                _useLineChart = !_useLineChart;
              });
            },
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // PERIOD SELECTOR (24 hours vs 7 days)
              Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppTheme.dividerColor),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: GestureDetector(
                        onTap: () => setState(() => _selectedPeriod = 1),
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 10),
                          decoration: BoxDecoration(
                            color: _selectedPeriod == 1
                                ? AppTheme.primary
                                : Colors.transparent,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            l10n.tr('period_24h'),
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: _selectedPeriod == 1
                                  ? Colors.white
                                  : AppTheme.textSecondary,
                              fontWeight: FontWeight.w700,
                              fontSize: 13,
                            ),
                          ),
                        ),
                      ),
                    ),
                    Expanded(
                      child: GestureDetector(
                        onTap: () => setState(() => _selectedPeriod = 7),
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 10),
                          decoration: BoxDecoration(
                            color: _selectedPeriod == 7
                                ? AppTheme.primary
                                : Colors.transparent,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            l10n.tr('period_7d'),
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: _selectedPeriod == 7
                                  ? Colors.white
                                  : AppTheme.textSecondary,
                              fontWeight: FontWeight.w700,
                              fontSize: 13,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              if (isLive && !useRemote) ...[
                const SizedBox(height: 24),
                if (_remoteHistory == null)
                  const Center(child: CircularProgressIndicator())
                else
                  Center(child: Text(l10n.tr('no_history'))),
              ],
              if (!isLive || useRemote) ...[
                if (_selectedPeriod == 7 &&
                    (!isLive ||
                        (lowest != null &&
                            lowest.soilMoisture <
                                provider.settings.minSoilMoisture))) ...[
                  const SizedBox(height: 12),

                  // KEY SCENARIO 4: WATER DEFICIT LOG CARD
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFFF3E0),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: const Color(0xFFFFCC80)),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.water_drop_outlined,
                            color: AppTheme.statusWarning, size: 26),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                l10n.tr('low_soil_moisture'),
                                style: const TextStyle(
                                  color: Color(0xFFE65100),
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                lowest == null
                                    ? l10n.tr('water_deficit_event')
                                    : '${lowest.soilMoisture.toStringAsFixed(1)}% · ${DateFormat('dd/MM HH:mm').format(lowest.timestamp.toLocal())}',
                                style: const TextStyle(
                                  color: Color(0xFF5D4037),
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 20),
                ],

                // CHART 1: SOIL MOISTURE (fl_chart M6)
                const SizedBox(height: 12),
                _buildBarChartCard(
                  title: l10n.tr('chart_soil_title'),
                  unit: '%',
                  icon: Icons.grass_rounded,
                  color: AppTheme.primaryLight,
                  values: soilValues,
                  labels: labels,
                  threshold: provider.settings.minSoilMoisture,
                  thresholdLabel:
                      '${l10n.tr('drought_threshold')} (${provider.settings.minSoilMoisture.toStringAsFixed(0)}%)',
                ),

                const SizedBox(height: 18),

                // CHART 2: AIR TEMPERATURE (fl_chart M6)
                _useLineChart
                    ? FlTelemetryChart(
                        title: tempChartTitle,
                        unit: tempUnit,
                        icon: Icons.thermostat_rounded,
                        color: AppTheme.primary,
                        values: displayedTempValues,
                        labels: labels,
                        threshold: displayedMaxTemp,
                        thresholdLabel:
                            '${l10n.tr('heat_threshold')} (${displayedMaxTemp.toStringAsFixed(0)}$tempUnit)',
                      )
                    : _buildBarChartCard(
                        title: tempChartTitle,
                        unit: tempUnit,
                        icon: Icons.thermostat_rounded,
                        color: AppTheme.primary,
                        values: displayedTempValues,
                        labels: labels,
                        threshold: displayedMaxTemp,
                        thresholdLabel:
                            '${l10n.tr('heat_threshold')} (${displayedMaxTemp.toStringAsFixed(0)}$tempUnit)',
                      ),

                const SizedBox(height: 20),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBarChartCard({
    required String title,
    required String unit,
    required IconData icon,
    required Color color,
    required List<double> values,
    required List<String> labels,
    required double threshold,
    required String thresholdLabel,
  }) {
    if (values.isEmpty) {
      return const SizedBox.shrink();
    }
    final double maxVal = values.reduce((a, b) => a > b ? a : b);
    final double minVal = values.reduce((a, b) => a < b ? a : b);
    final double denom = maxVal > 0 ? maxVal * 1.1 : 1.0;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppTheme.dividerColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title,
              style:
                  const TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
          const SizedBox(height: 16),
          SizedBox(
            height: 140,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: List.generate(values.length, (index) {
                final val = values[index];
                final isAlert = unit == '%' ? val < threshold : val > threshold;
                final heightFactor =
                    ((val - (minVal * 0.7)) / denom).clamp(0.15, 1.0);

                return Expanded(
                    child: Column(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    Text(
                      val.toStringAsFixed(0),
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        color: isAlert
                            ? AppTheme.statusDanger
                            : AppTheme.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Container(
                      width: 28,
                      height: 100 * heightFactor,
                      decoration: BoxDecoration(
                        color: isAlert
                            ? AppTheme.statusDanger
                            : color.withValues(alpha: 0.85),
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      index < labels.length ? labels[index] : '',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 11,
                        color: AppTheme.textMuted,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ));
              }),
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Container(width: 12, height: 3, color: AppTheme.statusDanger),
              const SizedBox(width: 6),
              Flexible(
                  child: Text(
                thresholdLabel,
                style: const TextStyle(
                  color: AppTheme.textMuted,
                  fontSize: 11,
                ),
              )),
            ],
          ),
        ],
      ),
    );
  }
}
