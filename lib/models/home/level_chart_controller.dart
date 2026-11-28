// language: Dart, file: lib/models/home/level_chart_controller.dart, target: Flutter desktop
// *Counts and percentages publish once per query instead of rebuilding the pie per entry.*
import 'package:fatah_workshop/models/common/database.dart';
import 'package:get/get.dart';

class LevelChartController extends GetxController {
  var db = SqlDb();
  num totalLevels = 0;
  final RxBool dataReady = false.obs;
  late RxMap levels = <String, num>{}.obs;
  late RxMap percentages = <String, String>{}.obs;

  Future<void> getLevels() async {
    final List<Map> rows = await db.executeQuery(
      query:
          "SELECT level, COUNT(*) as c FROM repair WHERE level IN (0,1,2) GROUP BY level",
    );

    final Map<String, num> counts = <String, num>{};
    num total = 0;
    for (final row in rows) {
      final int level = (row['level'] as num?)?.toInt() ?? -1;
      final String? key = switch (level) {
        0 => 'normal',
        1 => 'medium',
        2 => 'hard',
        _ => null,
      };
      if (key == null) continue;
      final num count = (row['c'] as num?) ?? 0;
      counts[key] = count;
      total += count;
    }

    final Map<String, String> ratios = <String, String>{};
    if (total > 0) {
      for (final MapEntry<String, num> entry in counts.entries) {
        ratios[entry.key] = ((entry.value / total) * 100).toStringAsFixed(1);
      }
    }

    totalLevels = total;
    levels.assignAll(counts);
    percentages.assignAll(ratios);
  }

  @override
  Future<void> onInit() async {
    await getLevels();
    dataReady.value = true;
    super.onInit();
  }
}
