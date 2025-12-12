import 'package:flutter_wilayah_indonesia/models/kabupaten_model.dart';
import 'package:flutter_wilayah_indonesia/services/wilayah_service.dart';
import 'package:get/get.dart';
import 'package:flutter_wilayah_indonesia/flutter_wilayah_indonesia.dart';

class KabupatenController extends GetxController {
  var kabupatenList = <Kabupaten>[].obs;

  Future<void> loadKabupaten(String idProvinsi) async {
    kabupatenList.value =
        await WilayahService.getKabupatenByProvinsi(idProvinsi);
  }
}
