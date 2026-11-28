// language: Dart, file: lib/models/home/home_list_view_controller.dart, target: Flutter desktop
// *Search runs debounced; row batches replace the observable list in one notification.*
import 'dart:async';

import 'package:fatah_workshop/models/common/database.dart';
import 'package:fatah_workshop/models/statistic/statics_controller.dart';
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class DataController extends GetxController {
  SqlDb db = SqlDb();

  late RxList data = <dynamic>[].obs;
  late RxList levels = <dynamic>[0, 1, 2].obs;
  RxBool normal = true.obs;
  RxBool medium = true.obs;
  RxBool hard = true.obs;
  final searchController = TextEditingController();

  Timer? _searchDebounce;
  int _queryGeneration = 0;

  Future<void> getData({String search = '', int? generation}) async {
    List<Map> result = <Map>[];
    if (search.isNotEmpty) {
      result = await db.executeQuery(
        query:
            "SELECT id, day, receive_n, item, serial_number, price, remark, level FROM repair WHERE item LIKE ? OR receive_n LIKE ? OR serial_number LIKE ? ORDER BY id DESC",
        args: ['%$search%', '$search%', '%$search%'],
      );
    } else if (levels.isNotEmpty) {
      final placeholders = List.filled(levels.length, '?').join(', ');
      result = await db.executeQuery(
        query:
            "SELECT id, day, receive_n, item, serial_number, price, remark, level FROM repair WHERE level IN ($placeholders) ORDER BY id DESC",
        args: levels.toList(),
      );
    }

    // A slower older query must never overwrite a newer search result.
    if (generation != null && generation != _queryGeneration) return;
    data.assignAll(result);
  }

  /// Debounce keystrokes and invalidate any in-flight query with a generation bump.
  void setSearch(String text) {
    _searchDebounce?.cancel();
    final int generation = ++_queryGeneration;
    _searchDebounce = Timer(const Duration(milliseconds: 280), () {
      unawaited(getData(search: text, generation: generation));
    });
  }

  void refreshListView() {
    _searchDebounce?.cancel();
    _queryGeneration++;
    searchController.clear();
    unawaited(getData());
  }

  Future<void> delete({required int id, required int index}) async {
    int response = await db.deleteData(table: "repair", id: id, colId: "id");
    if (response == 1) {
      var receiveN = data[index]['receive_n'];
      data.removeAt(index);
      refreshStatisticsIfRegistered();
      Get.snackbar(
        'Item deleted',
        'You delete item with R/N°: $receiveN',
        maxWidth: 300,
        duration: const Duration(seconds: 2),
        showProgressIndicator: true,
        progressIndicatorBackgroundColor: Colors.redAccent,
        borderRadius: 0.0,
        colorText: Colors.white,
        backgroundColor: Colors.red,
      );
    }
  }

  @override
  void onInit() {
    unawaited(getData());
    super.onInit();
  }

  @override
  void onClose() {
    _searchDebounce?.cancel();
    searchController.dispose();
    super.onClose();
  }
}
