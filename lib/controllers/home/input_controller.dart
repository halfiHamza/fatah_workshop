import 'dart:convert';
import 'dart:io';
import 'package:file_picker/file_picker.dart';
import 'package:mime/mime.dart';
import 'package:fatah_workshop/models/common/database.dart';
import 'package:fatah_workshop/models/statistic/statics_controller.dart';
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:multi_image_picker_view/multi_image_picker_view.dart';
import 'package:path_provider/path_provider.dart';

class InputController extends GetxController {
  final SqlDb db = SqlDb();

  RxBool edit = false.obs;
  RxInt dropDownValue = 0.obs;
  RxInt cardId = 0.obs;
  RxInt cardIndex = 0.obs;
  RxList pictures = [].obs;
  List<String> pictureColumns = ['picture_a', 'picture_b', 'picture_c'].obs;
  // input date controller
  RxString currentDate = DateFormat.yMMMEd()
      .format(DateTime.now())
      .obs; // current date; // current date
  RxString itemDate = DateFormat('y-MM-dd')
      .format(DateTime.now())
      .obs; // item date > current date | picked date
  // input form controller
  final receiveNumber = TextEditingController();
  final itemName = TextEditingController();
  final serialNumber = TextEditingController();
  final itemPrice = TextEditingController();
  final remark = TextEditingController();
  // item multi image picker controller
  final imageController = MultiImagePickerController(
      maxImages: 3,
      picker: pickImages,
      images: <ImageFile>[] // array of pre/default selected images
      );
  // clear form input cell
  restForm() {
    receiveNumber.clear();
    itemName.clear();
    serialNumber.clear();
    itemPrice.clear();
    remark.clear();
    dropDownValue.value = 0;
    pictures.clear();
    imageController.clearImages();
    edit.value = false;
  }

  Map<String, Object?> globalInput({num? price}) {
    final parsedPrice = price ?? double.tryParse(itemPrice.text.trim()) ?? 0;
    return {
      'day': '$itemDate',
      'receive_n': receiveNumber.text,
      'item': itemName.text,
      'serial_number':
          serialNumber.text.trim().isEmpty ? null : serialNumber.text.trim(),
      'price': parsedPrice,
      'remark': remark.text,
      'level': dropDownValue.value,
      'picture_a': pictures.isNotEmpty ? pictures[0] : null,
      'picture_b': pictures.length > 1 ? pictures[1] : null,
      'picture_c': pictures.length > 2 ? pictures[2] : null
    };
  }

  // get item pictures from database and put theme into image controller
  getPictures() async {
    imageController.clearImages();
    final Directory tempDir = await getTemporaryDirectory();
    List<Map> pictures =
        await db.getPictures(table: "repair", colId: 'id', id: cardId.value);
    if (pictures.isNotEmpty) {
      for (String column in pictureColumns) {
        if (pictures[0][column] != null) {
          final bytes = base64Decode(pictures[0][column] as String);
          String picExtension =
              extensionFromMime(lookupMimeType('', headerBytes: bytes) ?? '') ??
                  'png';
          if (picExtension == 'jpe') {
            picExtension = 'jpeg';
          }
          String picPath = '${tempDir.path.toString()}\\$column.$picExtension';
          await File(picPath).writeAsBytes(bytes, mode: FileMode.write);
          imageController.addImage(ImageFile(column,
              name: column, extension: picExtension, path: picPath));
        }
      }
    }
  }

  // encode pictures to base64 and append it to list of pictures
  convertPictures() async {
    pictures.clear();
    for (final image in imageController.images.toList()) {
      if (image.hasPath) {
        final bytes = await File(image.path.toString()).readAsBytes();
        pictures.add(base64Encode(bytes));
      }
    }
  }

  // insert item data into database
  Future<Map> addItem() async {
    final parsedPrice = double.tryParse(itemPrice.text.trim());
    if (parsedPrice == null) {
      Get.snackbar('Invalid price', 'Enter a valid price',
          backgroundColor: Colors.red, colorText: Colors.white);
      return {};
    }
    await convertPictures();
    Map<String, Object?> data = globalInput(price: parsedPrice);
    int response = await db.insertData(table: "repair", data: data);
    Map newItem = {
      'id': response,
      'day': '$itemDate',
      'receive_n': receiveNumber.text,
      'item': itemName.text,
      'price': parsedPrice,
      'remark': remark.text,
      'level': dropDownValue.value
    };
    if (response != 0) {
      restForm();
      refreshStatisticsIfRegistered();
    }
    Get.snackbar(
      'New item',
      'you have new item name: ${itemName.text} with Receive N°: ${receiveNumber.text}',
      maxWidth: 600,
      duration: const Duration(seconds: 2),
      showProgressIndicator: true,
      progressIndicatorBackgroundColor: Colors.greenAccent,
      borderRadius: 0.0,
      colorText: Colors.white,
      backgroundColor: Colors.green,
    );
    return newItem;
  }

  // get card data and put it into form inputs
  editCard({required Map card, required int index}) {
    edit.value = true;
    cardIndex.value = index;
    cardId.value = card['id'];
    currentDate.value = DateFormat.yMMMEd().format(DateTime.parse(card['day']));
    itemDate.value = DateFormat('y-MM-dd').format(DateTime.parse(card['day']));
    receiveNumber.text = card['receive_n']?.toString() ?? '';
    itemName.text = card['item']?.toString() ?? '';
    serialNumber.text = card['serial_number']?.toString() ?? '';
    final price = double.tryParse(card['price']?.toString() ?? '') ?? 0.0;
    itemPrice.text = price == price.roundToDouble()
        ? price.toInt().toString()
        : price.toString();
    remark.text = card['remark']?.toString() ?? '';
    dropDownValue.value = card['level'];
    getPictures();
    Get.snackbar(
      'Edit item',
      'edit item name: ${card['item']} with Receive N°: ${card['receive_n']}',
      maxWidth: 600,
      duration: const Duration(seconds: 3),
      borderRadius: 0.0,
      colorText: Colors.white,
      backgroundColor: Colors.blue,
    );
  }

  // update item data in database
  updateData() async {
    final parsedPrice = double.tryParse(itemPrice.text.trim());
    if (parsedPrice == null) {
      Get.snackbar('Invalid price', 'Enter a valid price',
          backgroundColor: Colors.red, colorText: Colors.white);
      return null;
    }
    await convertPictures();
    Map<String, Object?> data = globalInput(price: parsedPrice);
    int response = await db.updateData(
        table: "repair", colId: 'id', id: cardId.value, data: data);
    if (response == 1) {
      List<dynamic> editedItem = [
        cardIndex.value,
        {
          'id': cardId.value,
          'day': '$itemDate',
          'receive_n': receiveNumber.text,
          'item': itemName.text,
          'price': parsedPrice,
          'remark': remark.text,
          'level': dropDownValue.value
        }
      ];
      restForm();
      cardId.value = 0;
      cardIndex.value = 0;
      refreshStatisticsIfRegistered();
      return editedItem;
    }
  }
}

Future<List<ImageFile>> pickImages(int pickCount, Object? params) async {
  const allowed = ['png', 'jpg', 'jpeg'];
  final result = await FilePicker.pickFiles(
    allowMultiple: pickCount > 1,
    type: FileType.custom,
    allowedExtensions: allowed,
    withData: false,
  );
  if (result != null && result.files.isNotEmpty) {
    return result.files
        .where((e) =>
            e.extension != null && allowed.contains(e.extension!.toLowerCase()))
        .map(
          (e) => ImageFile(
            UniqueKey().toString(),
            name: e.name,
            extension: e.extension!,
            bytes: e.bytes,
            path: e.path,
          ),
        )
        .toList();
  }
  return [];
}
