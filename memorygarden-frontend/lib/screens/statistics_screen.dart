import 'package:flutter/material.dart';
import 'package:memorygarden/widgets/custom_dialogs.dart';
import 'package:provider/provider.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:memorygarden/providers/diary_provider.dart';
import 'package:memorygarden/widgets/custom_app_bar.dart';
import 'package:memorygarden/widgets/loading_animation.dart';
import 'package:memorygarden/widgets/error_widget.dart';
import 'package:memorygarden/utils/constants.dart';
import 'package:memorygarden/utils/app_utils.dart';

class StatisticsScreen extends StatefulWidget {
  const StatisticsScreen({super.key});

  @override
  State<StatisticsScreen> createState() => _StatisticsScreenState();
}

class _StatisticsScreenState extends State<StatisticsScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final DateTime _startDate = DateTime.now().subtract(const Duration(days: 30));
  final DateTime _endDate = DateTime.now();

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: StatisticsAppBar(tabController: _tabController),
      body: Consumer<DiaryProvider>(
        builder: (context, diaryProvider, child) {
          if (diaryProvider.isLoading) {
            return const LoadingAnimation(
              message: 'Analyzing your emotional journey...',
            );
          }

          if (diaryProvider.error != null) {
            return CustomErrorWidget(
              message: 'Failed to load statistics',
              details: diaryProvider.error,
              onRetry: () => diaryProvider.loadEntries(),
            );
          }

          return TabBarView(
            controller: _tabController,
            children: [
              EmotionChartView(diaryProvider: diaryProvider),
              MemoryMosaicView(diaryProvider: diaryProvider),
            ],
          );
        },
      ),
    );
  }
}

class EmotionChartView extends StatelessWidget {
  final DiaryProvider diaryProvider;

  const EmotionChartView({
    super.key,
    required this.diaryProvider,
  });

  @override
  Widget build(BuildContext context) {
    final emotionStats = diaryProvider.emotionStats;
    if (emotionStats.isEmpty) {
      return const Center(
        child: Text('No data available'),
      );
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Emotion Distribution Chart
          _buildEmotionPieChart(context, emotionStats),
          const SizedBox(height: 32),

          // Weekly Trend
          _buildWeeklyTrendChart(context),
          const SizedBox(height: 32),

          // Emotion Summary
          _buildEmotionSummary(context, emotionStats),
        ],
      ),
    );
  }

  Widget _buildEmotionPieChart(
    BuildContext context,
    Map<String, int> emotionStats,
  ) {
    final total = emotionStats.values.fold(0, (sum, count) => sum + count);

    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Emotion Distribution',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 24),
            SizedBox(
              height: 300,
              child: PieChart(
                PieChartData(
                  sections: emotionStats.entries.map((entry) {
                    final emotion = AppConstants.emotions[entry.key]!;
                    final percentage = (entry.value / total) * 100;
                    
                    return PieChartSectionData(
                      color: emotion.color,
                      value: entry.value.toDouble(),
                      title: '${percentage.toStringAsFixed(1)}%',
                      radius: 100,
                      titleStyle: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    );
                  }).toList(),
                  sectionsSpace: 2,
                  centerSpaceRadius: 40,
                  startDegreeOffset: -90,
                ),
              ),
            ),
            const SizedBox(height: 24),
            Wrap(
              spacing: 16,
              runSpacing: 8,
              children: emotionStats.entries.map((entry) {
                final emotion = AppConstants.emotions[entry.key]!;
                return _buildLegendItem(
                  context,
                  emoji: emotion.emoji,
                  label: emotion.name,
                  count: entry.value,
                  color: emotion.color,
                );
              }).toList(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildWeeklyTrendChart(BuildContext context) {
    final weeklyData = diaryProvider.getWeeklyEmotionData();

    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Weekly Trend',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 24),
            SizedBox(
              height: 200,
              child: LineChart(
                LineChartData(
                  gridData: const FlGridData(show: false),
                  titlesData: FlTitlesData(
                    leftTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: false),
                    ),
                    rightTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: false),
                    ),
                    topTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: false),
                    ),
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        getTitlesWidget: (value, meta) {
                          if (value.toInt() >= weeklyData.length) return const Text('');
                          final date = weeklyData[value.toInt()].date;
                          return Text(
                            AppUtils.formatShortDate(date),
                            style: const TextStyle(fontSize: 10),
                          );
                        },
                      ),
                    ),
                  ),
                  borderData: FlBorderData(show: false),
                  lineBarsData: [
                    LineChartBarData(
                      spots: weeklyData.asMap().entries.map((entry) {
                        return FlSpot(
                          entry.key.toDouble(),
                          entry.value.count.toDouble(),
                        );
                      }).toList(),
                      isCurved: true,
                      color: Colors.green,
                      barWidth: 3,
                      isStrokeCapRound: true,
                      dotData: const FlDotData(show: true),
                      belowBarData: BarAreaData(
                        show: true,
                        color: Colors.green.withOpacity(0.1),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmotionSummary(
    BuildContext context,
    Map<String, int> emotionStats,
  ) {
    final topEmotions = diaryProvider.getTopEmotions();

    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Emotion Summary',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            ...topEmotions.map((entry) {
              final emotion = AppConstants.emotions[entry.key]!;
              final percentage = (entry.value / emotionStats.values.fold(
                0,
                (sum, count) => sum + count,
              )) * 100;

              return Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          emotion.emoji,
                          style: const TextStyle(fontSize: 20),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          emotion.name,
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        const Spacer(),
                        Text(
                          '${percentage.toStringAsFixed(1)}%',
                          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            color: emotion.color,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    LinearProgressIndicator(
                      value: percentage / 100,
                      backgroundColor: emotion.color.withOpacity(0.1),
                      valueColor: AlwaysStoppedAnimation<Color>(emotion.color),
                    ),
                  ],
                ),
              );
            }),
          ],
        ),
      ),
    );
  }

  Widget _buildLegendItem(
    BuildContext context, {
    required String emoji,
    required String label,
    required int count,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 12,
        vertical: 6,
      ),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: color.withOpacity(0.3),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(emoji, style: const TextStyle(fontSize: 16)),
          const SizedBox(width: 4),
          Text(
            '$label: $count',
            style: Theme.of(context).textTheme.bodyMedium,
          ),
        ],
      ),
    );
  }
}

class MemoryMosaicView extends StatelessWidget {
  final DiaryProvider diaryProvider;

  const MemoryMosaicView({
    super.key,
    required this.diaryProvider,
  });

  @override
  Widget build(BuildContext context) {
    final entries = diaryProvider.sortedEntries;

    if (entries.isEmpty) {
      return const Center(
        child: Text('No memories to display'),
      );
    }

    return GridView.builder(
      padding: const EdgeInsets.all(8),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: AppUtils.getGridColumnCount(context),
        childAspectRatio: 1,
        crossAxisSpacing: 4,
        mainAxisSpacing: 4,
      ),
      itemCount: entries.length,
      itemBuilder: (context, index) {
        final entry = entries[index];
        final emotion = AppConstants.emotions[entry.emotion]!;

        return GestureDetector(
          onTap: () => _showMemoryDetails(context, entry),
          child: Container(
            decoration: BoxDecoration(
              color: emotion.color.withOpacity(0.2),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                color: emotion.color.withOpacity(0.5),
              ),
            ),
            child: Stack(
              alignment: Alignment.center,
              children: [
                if (entry.imageUrl != null)
                  Positioned.fill(
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: Image.network(
                        entry.imageUrl!,
                        fit: BoxFit.cover,
                      ),
                    ),
                  ),
                Container(
                  decoration: BoxDecoration(
                    color: entry.imageUrl != null
                        ? Colors.black.withOpacity(0.3)
                        : Colors.transparent,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        emotion.emoji,
                        style: const TextStyle(fontSize: 24),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        AppUtils.formatShortDate(entry.createdAt),
                        style: TextStyle(
                          color: entry.imageUrl != null
                              ? Colors.white
                              : Colors.black87,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _showMemoryDetails(BuildContext context, entry) {
    CustomDialogs.showMemoryDetailsDialog(
      context: context,
      emotion: entry.emotion,
      content: entry.content,
      imageUrl: entry.imageUrl,
      location: entry.location,
      createdAt: entry.createdAt,
    );
  }
}
