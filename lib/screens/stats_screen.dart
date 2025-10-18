import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';

import 'package:pdf/widgets.dart' as pw;
import 'package:path_provider/path_provider.dart';
import 'dart:io';

import 'package:body_count_detector/services/stats_service.dart';
import 'package:body_count_detector/services/storage_service.dart';

class StatsScreen extends StatefulWidget {
  const StatsScreen({super.key});

  @override
  State<StatsScreen> createState() => _StatsScreenState();
}

class _StatsScreenState extends State<StatsScreen> {
  final StatsService _statsService = StatsService(StorageService());
  bool _isLoading = true;
  int _totalEncounters = 0;
  double _averageRating = 0.0;
  int _longestStreak = 0;
  Map<String, int> _monthlyData = {};
  Map<int, int> _ratingData = {};

  @override
  void initState() {
    super.initState();
    _loadStats();
  }

  Future<void> _loadStats() async {
    setState(() {
      _isLoading = true;
    });

    try {
      final totalEncounters = await _statsService.getTotalEncounters();
      final averageRating = await _statsService.getAverageRating();
      final longestStreak = await _statsService.getLongestStreak();
      final monthlyData = await _statsService.getMonthlyBreakdown();
      final ratingData = await _statsService.getRatingDistribution();

      setState(() {
        _totalEncounters = totalEncounters;
        _averageRating = averageRating;
        _longestStreak = longestStreak;
        _monthlyData = monthlyData;
        _ratingData = ratingData;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error loading stats: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  List<BarChartGroupData> _getMonthlyBarGroups() {
    final List<BarChartGroupData> groups = [];
    final sortedEntries = _monthlyData.entries.toList()
      ..sort((a, b) => a.key.compareTo(b.key));

    for (int i = 0; i < sortedEntries.length; i++) {
      final entry = sortedEntries[i];
      groups.add(
        BarChartGroupData(
          x: i,
          barRods: [
            BarChartRodData(
              toY: entry.value.toDouble(),
              color: Colors.purple,
              width: 20,
              borderRadius: BorderRadius.zero,
            ),
          ],
        ),
      );
    }

    return groups;
  }

  List<PieChartSectionData> _getRatingPieSections() {
    final List<PieChartSectionData> sections = [];
    final sortedEntries = _ratingData.entries.toList()
      ..sort((a, b) => a.key.compareTo(b.key));

    // Define colors for different ratings
    final colors = [
      Colors.red,
      Colors.deepOrange,
      Colors.orange,
      Colors.amber,
      Colors.yellow,
      Colors.lightGreen,
      Colors.green,
      Colors.teal,
      Colors.blue,
      Colors.purple,
    ];

    for (int i = 0; i < sortedEntries.length; i++) {
      final entry = sortedEntries[i];
      if (entry.value > 0) {
        sections.add(
          PieChartSectionData(
            color: colors[entry.key - 1],
            value: entry.value.toDouble(),
            title: '${entry.key}',
            radius: 50,
            titleStyle: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
        );
      }
    }

    return sections;
  }

  Future<void> _generatePdfReport() async {
    try {
      final pdf = pw.Document();

      pdf.addPage(
        pw.Page(
          build: (pw.Context context) {
            return pw.Column(
              children: [
                pw.Text(
                  'Body Count Detector Report',
                  style: pw.TextStyle(
                    fontSize: 24,
                    fontWeight: pw.FontWeight.bold,
                  ),
                ),
                pw.SizedBox(height: 20),
                pw.Text('Generated on: ${DateTime.now()}'),
                pw.SizedBox(height: 20),
                pw.Row(
                  mainAxisAlignment: pw.MainAxisAlignment.spaceAround,
                  children: [
                    pw.Column(
                      children: [
                        pw.Text(
                          'Total Encounters',
                          style: pw.TextStyle(fontSize: 18),
                        ),
                        pw.Text(
                          '$_totalEncounters',
                          style: pw.TextStyle(
                            fontSize: 24,
                            fontWeight: pw.FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                    pw.Column(
                      children: [
                        pw.Text(
                          'Average Rating',
                          style: pw.TextStyle(fontSize: 18),
                        ),
                        pw.Text(
                          _averageRating.toStringAsFixed(1),
                          style: pw.TextStyle(
                            fontSize: 24,
                            fontWeight: pw.FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                    pw.Column(
                      children: [
                        pw.Text(
                          'Longest Streak',
                          style: pw.TextStyle(fontSize: 18),
                        ),
                        pw.Text(
                          '$_longestStreak days',
                          style: pw.TextStyle(
                            fontSize: 24,
                            fontWeight: pw.FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                pw.SizedBox(height: 20),
                pw.Text(
                  'Monthly Breakdown',
                  style: pw.TextStyle(
                    fontSize: 20,
                    fontWeight: pw.FontWeight.bold,
                  ),
                ),
                pw.SizedBox(height: 10),
                ..._monthlyData.entries.map(
                  (entry) => pw.Row(
                    mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                    children: [
                      pw.Text(entry.key),
                      pw.Text('${entry.value} encounters'),
                    ],
                  ),
                ),
              ],
            );
          },
        ),
      );

      // Save the PDF
      final dir = await getApplicationDocumentsDirectory();
      final file = File('${dir.path}/body_count_report.pdf');
      await file.writeAsBytes(await pdf.save());

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Report saved to ${file.path}'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error generating report: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Statistics'),
        centerTitle: true,
        actions: [
          IconButton(
            onPressed: _generatePdfReport,
            icon: const Icon(Icons.picture_as_pdf),
            tooltip: 'Generate PDF Report',
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _loadStats,
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Stats Summary Cards - Responsive Grid
                    LayoutBuilder(
                      builder: (context, constraints) {
                        // Use 2-column layout on wider screens, 1-column on narrow
                        final crossAxisCount =
                            constraints.maxWidth > 600 ? 2 : 1;
                        final cardWidth =
                            constraints.maxWidth / crossAxisCount - 8;

                        return Column(
                          children: [
                            Row(
                              children: [
                                SizedBox(
                                  width: cardWidth,
                                  child: _buildStatCard(
                                    title: 'Total Encounters',
                                    value: _totalEncounters.toString(),
                                    icon: Icons.people,
                                    color: Colors.purple,
                                  ),
                                ),
                                if (constraints.maxWidth > 600) ...[
                                  const SizedBox(width: 8),
                                  SizedBox(
                                    width: cardWidth,
                                    child: _buildStatCard(
                                      title: 'Average Rating',
                                      value: _averageRating.toStringAsFixed(1),
                                      icon: Icons.star,
                                      color: Colors.amber,
                                    ),
                                  ),
                                ]
                              ],
                            ),
                            if (constraints.maxWidth <= 600) ...[
                              const SizedBox(height: 8),
                              _buildStatCard(
                                title: 'Average Rating',
                                value: _averageRating.toStringAsFixed(1),
                                icon: Icons.star,
                                color: Colors.amber,
                              ),
                            ],
                            const SizedBox(height: 8),
                            Row(
                              children: [
                                SizedBox(
                                  width: cardWidth,
                                  child: _buildStatCard(
                                    title: 'Longest Streak',
                                    value: '$_longestStreak days',
                                    icon: Icons.local_fire_department,
                                    color: Colors.red,
                                  ),
                                ),
                                if (constraints.maxWidth > 600) ...[
                                  const SizedBox(width: 8),
                                  SizedBox(
                                    width: cardWidth,
                                    child: _buildStatCard(
                                      title: 'Achievements',
                                      value: _getAchievementCount().toString(),
                                      icon: Icons.emoji_events,
                                      color: Colors.green,
                                    ),
                                  ),
                                ]
                              ],
                            ),
                            if (constraints.maxWidth <= 600) ...[
                              const SizedBox(height: 8),
                              _buildStatCard(
                                title: 'Achievements',
                                value: _getAchievementCount().toString(),
                                icon: Icons.emoji_events,
                                color: Colors.green,
                              ),
                            ],
                          ],
                        );
                      },
                    ),
                    const SizedBox(height: 24),
                    // Monthly Chart
                    const Text(
                      'Monthly Breakdown',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 12),
                    if (_monthlyData.isEmpty)
                      const Center(
                        child: Text(
                          'No data available',
                          style: TextStyle(
                            color: Colors.grey,
                            fontStyle: FontStyle.italic,
                          ),
                        ),
                      )
                    else
                      SizedBox(
                        height: 220,
                        child: BarChart(
                          BarChartData(
                            barGroups: _getMonthlyBarGroups(),
                            titlesData: FlTitlesData(
                              bottomTitles: AxisTitles(
                                sideTitles: SideTitles(
                                  showTitles: true,
                                  getTitlesWidget: (value, meta) {
                                    final index = value.toInt();
                                    if (index >= 0 &&
                                        index < _monthlyData.length) {
                                      final keys = _monthlyData.keys.toList()
                                        ..sort();
                                      final key = keys[index];
                                      return Text(
                                        key,
                                        style: const TextStyle(
                                          fontSize: 10,
                                        ),
                                      );
                                    }
                                    return const Text('');
                                  },
                                ),
                              ),
                              leftTitles: AxisTitles(
                                sideTitles: SideTitles(showTitles: false),
                              ),
                              topTitles: AxisTitles(
                                sideTitles: SideTitles(showTitles: false),
                              ),
                              rightTitles: AxisTitles(
                                sideTitles: SideTitles(showTitles: false),
                              ),
                            ),
                            borderData: FlBorderData(show: false),
                            gridData: FlGridData(show: false),
                          ),
                        ),
                      ),
                    const SizedBox(height: 24),
                    // Rating Distribution
                    const Text(
                      'Rating Distribution',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 12),
                    if (_ratingData.values.every((value) => value == 0))
                      const Center(
                        child: Text(
                          'No data available',
                          style: TextStyle(
                            color: Colors.grey,
                            fontStyle: FontStyle.italic,
                          ),
                        ),
                      )
                    else
                      SizedBox(
                        height: 220,
                        child: PieChart(
                          PieChartData(
                            sections: _getRatingPieSections(),
                            centerSpaceRadius: 40,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
    );
  }

  Widget _buildStatCard({
    required String title,
    required String value,
    required IconData icon,
    required Color color,
  }) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, color: color),
                const SizedBox(width: 8),
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              value,
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }

  int _getAchievementCount() {
    int count = 0;
    if (_totalEncounters >= 1) count++; // First encounter
    if (_totalEncounters >= 5) count++; // Pentathlete
    if (_totalEncounters >= 10) count++; // Decathlete
    if (_totalEncounters >= 25) count++; // Silver century
    if (_totalEncounters >= 50) count++; // Golden century
    if (_longestStreak >= 7) count++; // Weekly streak
    if (_longestStreak >= 30) count++; // Monthly streak
    return count;
  }
}
