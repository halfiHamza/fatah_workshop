// language: Dart, file: lib/views/components/statistic/month_line_chart.dart, target: Flutter desktop
import 'package:fatah_workshop/models/statistic/statics_controller.dart';
import 'package:fatah_workshop/ui/themes.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class MonthsLineChart extends StatefulWidget {
  const MonthsLineChart({super.key, required this.controller});

  final StaticsController controller;

  @override
  State<MonthsLineChart> createState() => _LineChartState();
}

class _LineChartState extends State<MonthsLineChart> {
  final List<Color> gradientColors = [
    AppColors.contentColorCyan,
    AppColors.contentColorBlue,
  ];

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'MONTHLY STATISTICS',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: AppColors.contentColorBlue,
          ),
        ),
        Container(
          height: 200,
          padding: const EdgeInsets.all(10),
          child: AspectRatio(
            aspectRatio: 6,
            child: Obx(() {
              if (widget.controller.isLoading.value) {
                return const Center(child: CircularProgressIndicator());
              }
              if (widget.controller.errorMessage.value.isNotEmpty) {
                return Center(
                  child: Text(
                    widget.controller.errorMessage.value,
                    style: const TextStyle(color: Colors.red),
                    textAlign: TextAlign.center,
                  ),
                );
              }
              if (!widget.controller.hasData.value) {
                return const Center(child: Text('NO MONTHLY DATA YET!'));
              }

              return LineChart(
                LineChartData(
                  maxX: 12,
                  minX: 1,
                  maxY: widget.controller.maxY.value <= 0
                      ? 1
                      : widget.controller.maxY.value,
                  minY: 0,
                  titlesData: FlTitlesData(
                    show: true,
                    rightTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: false),
                    ),
                    topTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: false),
                    ),
                    leftTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: false),
                    ),
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        reservedSize: 30,
                        interval: 1,
                        getTitlesWidget: bottomTitleWidgets,
                      ),
                    ),
                  ),
                  gridData: FlGridData(
                    show: true,
                    drawVerticalLine: false,
                    getDrawingHorizontalLine: (_) => FlLine(
                      color: AppColors.mainGridLineColor,
                      strokeWidth: 1,
                    ),
                  ),
                  borderData: FlBorderData(show: false),
                  lineBarsData: [
                    LineChartBarData(
                      spots: widget.controller.flSpots
                          .map((spot) {
                            final month = double.tryParse(
                                spot['month']?.toString() ?? '');
                            if (month == null) return null;
                            return FlSpot(
                              month,
                              StaticsController.toDouble(spot['total']),
                            );
                          })
                          .whereType<FlSpot>()
                          .toList(),
                      isCurved: true,
                      gradient: LinearGradient(colors: gradientColors),
                      barWidth: 2,
                      isStrokeCapRound: true,
                      dotData: const FlDotData(show: true),
                      belowBarData: BarAreaData(
                        show: true,
                        gradient: LinearGradient(
                          colors: gradientColors
                              .map((color) => color.withValues(alpha: 0.3))
                              .toList(),
                        ),
                      ),
                    ),
                  ],
                ),
              );
            }),
          ),
        ),
      ],
    );
  }
}

Widget bottomTitleWidgets(double value, TitleMeta meta) {
  const style = TextStyle(fontWeight: FontWeight.w600, fontSize: 14);

  const months = <int, String>{
    1: 'Jan',
    2: 'Feb',
    3: 'Mar',
    4: 'Apr',
    5: 'May',
    6: 'Jun',
    7: 'Jul',
    8: 'Aug',
    9: 'Sep',
    10: 'Oct',
    11: 'Nov',
    12: 'Dec',
  };

  final label = months[value.round()];
  if (label == null) return const SizedBox.shrink();

  return SideTitleWidget(
    meta: meta,
    child: Text(label, style: style),
  );
}
