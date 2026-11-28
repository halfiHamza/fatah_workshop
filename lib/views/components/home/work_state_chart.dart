import 'package:fatah_workshop/l10n/l10n.dart';
import 'package:fatah_workshop/ui/themes.dart';
import 'package:fatah_workshop/models/home/work_state_controller.dart';
import 'package:fl_chart/fl_chart.dart';
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:get/get.dart';

class WorkLineChart extends StatefulWidget {
  const WorkLineChart({super.key});

  @override
  State<WorkLineChart> createState() => _LineChartState();
}

class _LineChartState extends State<WorkLineChart> {
  final WorkStateController workStateController =
      Get.put(WorkStateController());

  List<Color> gradientColors = [
    AppColors.contentColorCyan,
    AppColors.contentColorBlue,
  ];

  bool showAvg = false;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          l10n.workStateTitle,
          style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: AppColors.contentColorBlue),
        ),
        Stack(children: [
          Container(
              padding: const EdgeInsets.all(10),
              height: 200,
              child: AspectRatio(
                aspectRatio: 4,
                child: Obx(() => workStateController.dataReady.value
                    ? LineChart(LineChartData(
                    maxX: 12,
                    minX: 1,
                    maxY: workStateController.maxY.value,
                    minY: workStateController.minY.value,
                    titlesData: const FlTitlesData(
                        show: true,
                        rightTitles: AxisTitles(
                          sideTitles: SideTitles(showTitles: false),
                        ),
                        topTitles: AxisTitles(
                          sideTitles: SideTitles(showTitles: false),
                        ),
                        leftTitles: AxisTitles(
                          sideTitles: SideTitles(showTitles: false),
                        ),
                        bottomTitles: AxisTitles(
                            sideTitles: SideTitles(
                                showTitles: true,
                                reservedSize: 30,
                                interval: 1,
                                getTitlesWidget: bottomTitleWidgets))),
                    gridData: const FlGridData(show: false),
                    borderData: FlBorderData(
                        border: Border.all(style: BorderStyle.none)),
                    lineBarsData: [
                      LineChartBarData(
                        spots: List.generate(
                            workStateController.flSpots.length,
                                (index) => FlSpot(
                              double.parse(workStateController.flSpots[index]['month']),
                              workStateController.flSpots[index]['total'] / 1,
                            )
                        ),
                        isCurved: true,
                        gradient: LinearGradient(
                          colors: gradientColors,
                        ),
                        barWidth: 2,
                        isStrokeCapRound: true,
                        dotData: const FlDotData(
                          show: false,
                        ),
                        belowBarData: BarAreaData(
                          show: true,
                          gradient: LinearGradient(
                            colors: gradientColors
// ignore: deprecated_member_use
                                .map((color) => color.withValues(alpha: 0.3))
                                .toList(),
                          ),
                        ),
                      )
                    ]), duration: Duration.zero)
                    : const SizedBox()),
              )),
        ]),
      ],
    );
  }
}

Widget bottomTitleWidgets(double value, TitleMeta meta) {
  const style = TextStyle(
    fontWeight: FontWeight.w600,
    fontSize: 14,
  );
  final int month = value.round();
  final String label = month < 1 || month > 12
      ? ''
      : DateFormat.MMM().format(DateTime(2000, month));

  return SideTitleWidget(
    meta: meta,
    child: label.isEmpty ? const SizedBox.shrink() : Text(label, style: style),
  );
}
