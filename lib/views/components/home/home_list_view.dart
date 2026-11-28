import 'package:fatah_workshop/controllers/home/input_controller.dart';
import 'package:fatah_workshop/l10n/l10n.dart';
import 'package:fatah_workshop/models/home/home_list_view_controller.dart';
import 'package:fatah_workshop/models/home/level_chart_controller.dart';
import 'package:fatah_workshop/models/home/pictures_controller.dart';
import 'package:fatah_workshop/models/statistic/statics_controller.dart';
import 'package:fluentui_system_icons/fluentui_system_icons.dart';
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:responsive_grid_list/responsive_grid_list.dart';

class DataGridView extends StatefulWidget {
  const DataGridView({super.key});

  @override
  State<DataGridView> createState() => _DataGridViewState();
}

class _DataGridViewState extends State<DataGridView> {
  final DataController controller = Get.put(DataController());
  final PicturesController picturesController = Get.put(PicturesController());
  final InputController inputController = Get.put(InputController());
  final LevelChartController levelController = Get.put(LevelChartController());

  List<Color> levelColor = [Colors.blue, Colors.orange, Colors.red];

  Future<bool> deleteCard({required int id, required int index}) async {
    return await showDialog<bool>(
            context: context,
            builder: (context) {
              return AlertDialog(
                contentPadding: const EdgeInsets.all(2.0),
                shape: const RoundedRectangleBorder(
                    borderRadius: BorderRadius.all(Radius.circular(6.0))),
                icon: const Icon(
                  FluentIcons.delete_dismiss_24_regular,
                  size: 50,
                ),
                iconColor: const Color(0xFF526480),
                content: SizedBox(
                  height: 40,
                  child: Column(
                    children: [
                      Text(l10n.confirmDeleteItem),
                    ],
                  ),
                ),
                actionsAlignment: MainAxisAlignment.spaceAround,
                actions: [
                  TextButton(
                      onPressed: () {
                        Navigator.pop(context);
                      },
                      child: Text(
                        l10n.cancel,
                        style: const TextStyle(color: Colors.lightBlue),
                      )),
                  TextButton(
                      onPressed: () {
                        controller.delete(id: id, index: index);
                        levelController.getLevels();
                        Navigator.pop(context);
                      },
                      child: Text(
                        l10n.delete,
                        style: const TextStyle(color: Colors.red),
                      )),
                ],
              );
            }) ??
        false;
  }

  @override
  Widget build(BuildContext context) {
    final List<String> level = [
      l10n.levelNormal,
      l10n.levelMedium,
      l10n.levelHard,
    ];
    return Obx(() {
          return controller.data.isNotEmpty ? ResponsiveGridList(
            horizontalGridMargin: 20,
            verticalGridMargin: 20,
            minItemWidth: 300,
            minItemsPerRow: 1,
            children: List.generate(
              controller.data.length,
              (index) => Card(
                child: Padding(
                  padding: const EdgeInsets.all(10.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(level[controller.data[index]['level']],
                              style: TextStyle(
                                fontWeight: FontWeight.w500,
                                color:
                                    levelColor[controller.data[index]['level']],
                              )),
                          Text(l10n.receiveNumberInfo(
                              '${controller.data[index]['receive_n']}')),
                          Text(
                            DateFormat.yMMMd().format(DateTime.parse(
                                "${controller.data[index]['day']}")),
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                            ),
                          )
                        ],
                      ),
                      const Divider(),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  softWrap: true,
                                  '${controller.data[index]['item']}',
                                  style: const TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w600,
                                  ),
                                  overflow: TextOverflow.clip,
                                ),
                                if (controller.data[index]['serial_number'] != null &&
                                    controller.data[index]['serial_number'].toString().trim().isNotEmpty)
                                  Padding(
                                    padding: const EdgeInsets.only(top: 4),
                                    child: Text(
                                      '${l10n.serialLabel} ${controller.data[index]['serial_number']}',
                                      style: const TextStyle(
                                        fontSize: 13,
                                        fontWeight: FontWeight.w500,
                                        color: Colors.grey,
                                      ),
                                    ),
                                  ),
                                const SizedBox(
                                  height: 15,
                                ),
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      softWrap: true,
                                      l10n.remarkLabel,
                                      style: TextStyle(
                                          fontWeight: FontWeight.w600,
                                          color: Colors.grey[400]),
                                    ),
                                    Text(controller.data[index]['remark'] ==
                                            null
                                        ? ""
                                        : "${controller.data[index]['remark']}")
                                  ],
                                )
                              ],
                            ),
                          ),
                          const SizedBox(
                            width: 10,
                          ),
                          Text(
                              l10n.priceWithCurrency(
                                StaticsController.formatAmount(
                                    controller.data[index]['price']),
                                l10n.currencySuffix,
                              ),
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                              color: Colors.green,
                            ),
                          )
                        ],
                      ),
                      const SizedBox(
                        height: 15,
                      ),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          IconButton(
                              onPressed: () {
                                picturesController.showPictures(
                                    context: context,
                                    id: controller.data[index]['id'] as int);
                              },
                              tooltip: l10n.itemPictures,
                              icon: const Icon(
                                FluentIcons.camera_16_regular,
                                size: 20,
                              )),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              IconButton(
                                  onPressed: () {
                                    inputController.editCard(card: controller.data[index], index: index);
                                  },
                                  tooltip: l10n.editThisItem,
                                  icon: const Icon(
                                    FluentIcons
                                        .text_bullet_list_square_edit_20_regular,
                                    size: 20,
                                  )),
                              IconButton(
                                  onPressed: () => deleteCard(
                                      id: controller.data[index]['id'] as int,
                                      index: index),
                                  tooltip: l10n.deleteThisItem,
                                  icon: const Icon(
                                    FluentIcons.delete_12_regular,
                                    size: 20,
                                  ))
                            ],
                          ),
                        ],
                      )
                    ],
                  ),
                ),
              ),
            ),
          ) : Center(child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(FluentIcons.bot_24_regular, size: 60, color: Colors.grey[400],),
              Text(l10n.noItemYet, style: TextStyle(fontWeight: FontWeight.w600, fontSize: 24, color: Colors.grey[400]),)
            ],
          ),);
        });
  }
}
