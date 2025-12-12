import 'package:flutter/material.dart';
import 'package:flutter_wilayah_indonesia/models/kelurahan_model.dart';
import 'package:flutter_wilayah_indonesia/models/provinsi_model.dart';
import 'package:flutter_wilayah_indonesia/models/kabupaten_model.dart';
import 'package:flutter_wilayah_indonesia/models/kecamatan_model.dart';
import 'package:flutter_wilayah_indonesia/models/kelurahan_model.dart';
import 'package:flutter_wilayah_indonesia/services/wilayah_service.dart';
import 'package:google_fonts/google_fonts.dart';

import 'pesan_tiket_page.dart'; // <-- Tambahkan ini di paling atas

// =============================
// CONTROLLER PROVINSI
// =============================
class ProvinsiController {
  List<Provinsi> list = [];
  Provinsi? selected;

  Future<void> load() async {
    list = await WilayahService.getProvinsi();
  }
}

// =============================
// CONTROLLER KABUPATEN
// =============================
class KabupatenController {
  List<Kabupaten> list = [];
  Kabupaten? selected;

  Future<void> load(String provID) async {
    list = await WilayahService.getKabupatenByProvinsi(provID);
  }
}

// =============================
// CONTROLLER KECAMATAN
// =============================
class KecamatanController {
  List<Kecamatan> list = [];
  Kecamatan? selected;

  Future<void> load(String kabID) async {
    list = await WilayahService.getKecamatanByKabupaten(kabID);
  }
}

// =============================
// CONTROLLER KELURAHAN
// =============================
class KelurahanController {
  List<Kelurahan> list = [];
  Kelurahan? selected;

  Future<void> load(String kecID) async {
    list = await WilayahService.getKelurahanByKecamatan(kecID);
  }
}

// =============================
// DROPDOWN GENERIK
// =============================
class WilayahDropdown<T> extends StatelessWidget {
  final List<T> items;
  final T? selected;
  final String hintText;
  final Function(T?) onChanged;
  final String Function(T) getLabel;

  const WilayahDropdown({
    super.key,
    required this.items,
    required this.selected,
    required this.hintText,
    required this.onChanged,
    required this.getLabel,
  });

  @override
  Widget build(BuildContext context) {
    return DropdownButtonFormField<T>(
      decoration: InputDecoration(
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
      ),
      hint: Text(hintText),
      value: selected,
      items: items.map((e) => DropdownMenuItem(value: e, child: Text(getLabel(e)))).toList(),
      onChanged: onChanged,
    );
  }
}

// ======================================================
// =============== HALAMAN HOME ==========================
// ======================================================

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  // Controllers
  final provAsalCtrl = ProvinsiController();
  final kabAsalCtrl = KabupatenController();
  final kecAsalCtrl = KecamatanController();
  final KelurahanAsalCtrl = KelurahanController();

  final provTujuanCtrl = ProvinsiController();
  final kabTujuanCtrl = KabupatenController();
  final kecTujuanCtrl = KecamatanController();
  final KelurahanTujuanCtrl = KelurahanController();

  bool loadingAsal = true;
  bool loadingTujuan = true;

  // variabel showResult tidak dipakai lagi (tapi tetap dibiarkan supaya tidak error)
  bool showResult = false;

  @override
  void initState() {
    super.initState();
    _loadProvinsi();
  }

  Future<void> _loadProvinsi() async {
    await provAsalCtrl.load();
    await provTujuanCtrl.load();
    setState(() {
      loadingAsal = false;
      loadingTujuan = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SingleChildScrollView(
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [Color(0xFF1EBE4A), Color(0xFF0B8F3E)],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                ),
              ),
              child: Column(
                children: [
                  const SizedBox(height: 20),
                  Image.asset("assets/beranda (3).png", height: 260, fit: BoxFit.contain),
                  const SizedBox(height: 12),
                  Text(
                    "Selalu Siap Menjadi\nBagian Dalam Cerita\nPerjalanan Anda.",
                    textAlign: TextAlign.center,
                    style: GoogleFonts.poppins(
                        color: Colors.white, fontSize: 22, fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 24),
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text("Asal Keberangkatan",
                            style: GoogleFonts.poppins(
                                fontSize: 14, fontWeight: FontWeight.w600)),
                        const SizedBox(height: 8),
                        // Dropdown Provinsi Asal
                        WilayahDropdown<Provinsi>(
                          items: provAsalCtrl.list,
                          selected: provAsalCtrl.selected,
                          hintText: "Pilih Provinsi Asal",
                          getLabel: (p) => p.nama,
                          onChanged: (prov) async {
                            provAsalCtrl.selected = prov;
                            kabAsalCtrl.selected = null;
                            kecAsalCtrl.selected = null;
                            KelurahanAsalCtrl.selected = null;
                            kabAsalCtrl.list = [];
                            kecAsalCtrl.list = [];
                            KelurahanAsalCtrl.list = [];
                            if (prov != null) {
                              await kabAsalCtrl.load(prov.id);
                            }
                            setState(() {});
                          },
                        ),
                        const SizedBox(height: 10),
                        WilayahDropdown<Kabupaten>(
                          items: kabAsalCtrl.list,
                          selected: kabAsalCtrl.selected,
                          hintText: "Pilih Kabupaten Asal",
                          getLabel: (k) => k.nama,
                          onChanged: (kab) async {
                            kabAsalCtrl.selected = kab;
                            kecAsalCtrl.selected = null;
                            KelurahanAsalCtrl.selected = null;
                            kecAsalCtrl.list = [];
                            KelurahanAsalCtrl.list = [];
                            if (kab != null) {
                              await kecAsalCtrl.load(kab.id);
                            }
                            setState(() {});
                          },
                        ),
                        const SizedBox(height: 10),
                        WilayahDropdown<Kecamatan>(
                          items: kecAsalCtrl.list,
                          selected: kecAsalCtrl.selected,
                          hintText: "Pilih Kecamatan Asal",
                          getLabel: (kec) => kec.nama,
                          onChanged: (kec) async {
                            kecAsalCtrl.selected = kec;
                            KelurahanAsalCtrl.selected = null;
                            KelurahanAsalCtrl.list = [];
                            if (kec != null) {
                              await KelurahanAsalCtrl.load(kec.id);
                            }
                            setState(() {});
                          },
                        ),
                        const SizedBox(height: 10),
                        WilayahDropdown<Kelurahan>(
                          items: KelurahanAsalCtrl.list,
                          selected: KelurahanAsalCtrl.selected,
                          hintText: "Pilih Kelurahan Asal",
                          getLabel: (d) => d.nama,
                          onChanged: (Kelurahan) {
                            KelurahanAsalCtrl.selected = Kelurahan;
                            setState(() {});
                          },
                        ),
                        const SizedBox(height: 18),

                        // ================== TUJUAN ===================
                        Text("Tujuan Keberangkatan",
                            style: GoogleFonts.poppins(
                                fontSize: 14, fontWeight: FontWeight.w600)),
                        const SizedBox(height: 8),
                        WilayahDropdown<Provinsi>(
                          items: provTujuanCtrl.list,
                          selected: provTujuanCtrl.selected,
                          hintText: "Pilih Provinsi Tujuan",
                          getLabel: (p) => p.nama,
                          onChanged: (prov) async {
                            provTujuanCtrl.selected = prov;
                            kabTujuanCtrl.selected = null;
                            kecTujuanCtrl.selected = null;
                            KelurahanTujuanCtrl.selected = null;
                            kabTujuanCtrl.list = [];
                            kecTujuanCtrl.list = [];
                            KelurahanTujuanCtrl.list = [];
                            if (prov != null) await kabTujuanCtrl.load(prov.id);
                            setState(() {});
                          },
                        ),
                        const SizedBox(height: 10),
                        WilayahDropdown<Kabupaten>(
                          items: kabTujuanCtrl.list,
                          selected: kabTujuanCtrl.selected,
                          hintText: "Pilih Kabupaten Tujuan",
                          getLabel: (k) => k.nama,
                          onChanged: (kab) async {
                            kabTujuanCtrl.selected = kab;
                            kecTujuanCtrl.selected = null;
                            KelurahanTujuanCtrl.selected = null;
                            kecTujuanCtrl.list = [];
                            KelurahanTujuanCtrl.list = [];
                            if (kab != null) await kecTujuanCtrl.load(kab.id);
                            setState(() {});
                          },
                        ),
                        const SizedBox(height: 10),
                        WilayahDropdown<Kecamatan>(
                          items: kecTujuanCtrl.list,
                          selected: kecTujuanCtrl.selected,
                          hintText: "Pilih Kecamatan Tujuan",
                          getLabel: (kec) => kec.nama,
                          onChanged: (kec) async {
                            kecTujuanCtrl.selected = kec;
                            KelurahanTujuanCtrl.selected = null;
                            KelurahanTujuanCtrl.list = [];
                            if (kec != null) await KelurahanTujuanCtrl.load(kec.id);
                            setState(() {});
                          },
                        ),
                        const SizedBox(height: 10),
                        WilayahDropdown<Kelurahan>(
                          items: KelurahanTujuanCtrl.list,
                          selected: KelurahanTujuanCtrl.selected,
                          hintText: "Pilih Kelurahan Tujuan",
                          getLabel: (d) => d.nama,
                          onChanged: (Kelurahan) {
                            KelurahanTujuanCtrl.selected = Kelurahan;
                            setState(() {});
                          },
                        ),
                        const SizedBox(height: 20),

                        // === TOMBOL YANG SUDAH DIUBAH (langsung ke halaman pemesanan) ===
                        GestureDetector(
                          onTap: () {
                            // Validasi semua sudah dipilih
                            if (provAsalCtrl.selected != null &&
                                kabAsalCtrl.selected != null &&
                                kecAsalCtrl.selected != null &&
                                KelurahanAsalCtrl.selected != null &&
                                provTujuanCtrl.selected != null &&
                                kabTujuanCtrl.selected != null &&
                                kecTujuanCtrl.selected != null &&
                                KelurahanTujuanCtrl.selected != null) {

                              // Buat string alamat lengkap
                              String asal = "${KelurahanAsalCtrl.selected!.nama}, ${kecAsalCtrl.selected!.nama}, ${kabAsalCtrl.selected!.nama}, ${provAsalCtrl.selected!.nama}";
                              String tujuan = "${KelurahanTujuanCtrl.selected!.nama}, ${kecTujuanCtrl.selected!.nama}, ${kabTujuanCtrl.selected!.nama}, ${provTujuanCtrl.selected!.nama}";

                              // Langsung pindah ke halaman Pesan Tiket
                              Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (context) => PesanTiketPage(asal: asal, tujuan: tujuan),
                                ),
                              );
                            } else {
                              // Kalau ada yang kosong
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text("Harap lengkapi semua kolom terlebih dahulu"),
                                  backgroundColor: Colors.redAccent,
                                ),
                              );
                            }
                          },
                          child: Container(
                            width: double.infinity,
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            decoration: BoxDecoration(
                              color: const Color(0xFF0B8F3E),
                              borderRadius: BorderRadius.circular(12),
                              boxShadow: const [
                                BoxShadow(color: Colors.black26, blurRadius: 6, offset: Offset(0, 3))
                              ],
                            ),
                            child: Center(
                              child: Text(
                                "Cari Tiket",
                                style: GoogleFonts.poppins(
                                  color: Colors.white,
                                  fontSize: 17,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            // Kotak hasil tidak dipakai lagi, tapi dibiarkan supaya tidak error
            // if (showResult) ... 
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }
}