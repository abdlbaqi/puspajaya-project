import 'package:get/get.dart';
import 'package:flutter_wilayah_indonesia/models/kelurahan_model.dart';
import 'package:flutter_wilayah_indonesia/services/wilayah_service.dart';

class DesaController extends GetxController {
  var desaList = <Kelurahan>[].obs;

  Future<void> loadDesa(String idKecamatan) async {
    desaList.value = await WilayahService.getKelurahanByKecamatan(idKecamatan);
  }
}
