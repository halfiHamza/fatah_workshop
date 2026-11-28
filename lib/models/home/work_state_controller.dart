// language: Dart, file: lib/models/home/work_state_controller.dart, target: Flutter desktop
// *Spots publish in one notification; the chart waits on dataReady instead of painting partial data.*
import 'dart:async';

import 'package:fatah_workshop/models/common/database.dart';
import 'package:get/get.dart';

class WorkStateController extends GetxController {
  var db = SqlDb();

  final RxBool dataReady = false.obs;
  late RxList flSpots = <dynamic>[].obs;
  late RxDouble maxY = 0.0.obs;
  late RxDouble minY = 0.0.obs;

  Future<void> getWorkState() async {
    List<Map> response = await db.executeQuery(
      query:
          "SELECT strftime('%m', day) as month, COUNT(id) as total FROM repair GROUP BY strftime('%m', day)",
    );

    if (response.isEmpty) {
      flSpots.assignAll(<dynamic>[]);
      maxY.value = 0.0;
      minY.value = 0.0;
      dataReady.value = true;
      return;
    }

    final List<num> totals = <num>[];
    for (final Map row in response) {
      totals.add((row['total'] as num?) ?? 0);
    }
    flSpots.assignAll(response.asMap().values);
    maxY.value = (totals.reduce((a, b) => a > b ? a : b) / 1).toDouble();
    minY.value = (totals.reduce((a, b) => a < b ? a : b) / 1).toDouble();
    dataReady.value = true;
  }

  @override
  void onInit() {
    unawaited(getWorkState());
    super.onInit();
  }
}
