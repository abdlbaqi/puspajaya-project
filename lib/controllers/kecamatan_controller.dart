// controllers/kecamatan_controller.dart
import 'package:get/get.dart';
import 'package:flutter_wilayah_indonesia/models/kecamatan_model.dart';
import 'package:flutter_wilayah_indonesia/services/wilayah_service.dart';

class KecamatanController extends GetxController {
  var kecamatanList = <Kecamatan>[].obs;

  Future<void> loadKecamatan(String idKabupaten) async {
    kecamatanList.value =
        await WilayahService.getKecamatanByKabupaten(idKabupaten);
  }
}
