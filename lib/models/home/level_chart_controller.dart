import 'package:fatah_workshop/models/common/database.dart';
import 'package:get/get.dart';

class LevelChartController extends GetxController {
  var db = SqlDb();
  late num totalLevels = 0;
  late RxMap levels = {}.obs;
  late RxMap percentages = {}.obs;

  getLevels() async {
    levels.clear();
    totalLevels = 0;
    percentages.clear();

    List<Map> rows = await db.executeQuery(
        query: "SELECT level, COUNT(*) as c FROM repair WHERE level IN (0,1,2) GROUP BY level");
    for (final row in rows) {
      final level = row['level'];
      final count = row['c'];
      if (level == 0) levels['normal'] = count;
      if (level == 1) levels['medium'] = count;
      if (level == 2) levels['hard'] = count;
    }

    if (levels.isNotEmpty) {
      levels.forEach((key, value) => totalLevels = totalLevels + value);
      levels.forEach((key, value) {
        percentages.addEntries([MapEntry<String, String>(key, ((value / totalLevels.toInt()) * 100).toStringAsFixed(1))]);
      });
    }
  }

  @override
  void onInit() async {
    await getLevels();
    super.onInit();
  }
}
