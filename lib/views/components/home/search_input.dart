import 'package:fatah_workshop/l10n/l10n.dart';
import 'package:fatah_workshop/models/home/home_list_view_controller.dart';
import 'package:fluentui_system_icons/fluentui_system_icons.dart';
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class SearchInput extends StatelessWidget {
  SearchInput({super.key});
  final DataController dataController = Get.put(DataController());

  @override
  Widget build(BuildContext context) {
    return Container(
        margin: const EdgeInsets.symmetric(vertical: 25, horizontal: 20),
        width: 400,
        height: 42,
        child: SearchBar(
          controller: dataController.searchController,
          onChanged: (text) {
            dataController.getData(search: text);
          },
          leading: const Icon(FluentIcons.search_28_filled),
          trailing: [IconButton(
            onPressed: () {
              dataController.refreshListView();
            },
            icon: const Icon(FluentIcons.arrow_clockwise_48_regular),
          )],
          hintText: l10n.searchHint,
// ignore: deprecated_member_use
          hintStyle: const WidgetStatePropertyAll(TextStyle(fontWeight: FontWeight.w600, letterSpacing: 1.5)),
// ignore: deprecated_member_use
          padding: const WidgetStatePropertyAll(
              EdgeInsets.only(left: 15, bottom: 2.5, right: 10)),
        ));
  }
}
