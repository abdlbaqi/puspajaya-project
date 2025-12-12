import 'package:flutter_wilayah_indonesia/models/provinsi_model.dart';
import 'package:flutter_wilayah_indonesia/services/wilayah_service.dart';
import 'package:get/get.dart';
import 'package:flutter_wilayah_indonesia/flutter_wilayah_indonesia.dart';

class ProvinsiController extends GetxController {
  var provinsiList = <Provinsi>[].obs;

  @override
  void onInit() {
    super.onInit();
    loadProvinsi();
  }

  Future<void> loadProvinsi() async {
    provinsiList.value = await WilayahService.getProvinsi();
  }
}
