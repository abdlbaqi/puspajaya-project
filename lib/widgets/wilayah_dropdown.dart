import 'package:flutter/material.dart';
import 'package:flutter_wilayah_indonesia/flutter_wilayah_indonesia.dart';
import 'package:flutter_wilayah_indonesia/models/kabupaten_model.dart';
import 'package:flutter_wilayah_indonesia/models/provinsi_model.dart';
import 'package:flutter_wilayah_indonesia/services/wilayah_service.dart';

class WilayahDropdown extends StatefulWidget {
  final void Function(Provinsi?) onProvinsiChanged;
  final void Function(Kabupaten?) onKabupatenChanged;
  final String provHint;
  final String kabHint;

  const WilayahDropdown({
    super.key,
    required this.onProvinsiChanged,
    required this.onKabupatenChanged,
    this.provHint = 'Pilih Provinsi',
    this.kabHint = 'Pilih Kabupaten',
  });

  @override
  State<WilayahDropdown> createState() => _WilayahDropdownState();
}

class _WilayahDropdownState extends State<WilayahDropdown> {
  Provinsi? selectedProvinsi;
  Kabupaten? selectedKabupaten;

  List<Provinsi> provinsiList = [];
  List<Kabupaten> kabupatenList = [];

  bool loadingProv = true;
  bool loadingKab = false;

  @override
  void initState() {
    super.initState();
    loadProvinsi();
  }

  Future<void> loadProvinsi() async {
    setState(() => loadingProv = true);
    try {
      provinsiList = await WilayahService.getProvinsi();
    } catch (e) {
      provinsiList = [];
      // optionally show debug print
      // debugPrint('loadProvinsi error: $e');
    } finally {
      setState(() => loadingProv = false);
    }
  }

  Future<void> loadKabupaten(String provId) async {
    setState(() {
      loadingKab = true;
      kabupatenList = [];
      selectedKabupaten = null;
    });

    try {
      kabupatenList = await WilayahService.getKabupatenByProvinsi(provId);
    } catch (e) {
      kabupatenList = [];
      // debugPrint('loadKabupaten error: $e');
    } finally {
      setState(() => loadingKab = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Provinsi dropdown
        loadingProv
            ? const SizedBox(
                height: 56,
                child: Center(child: CircularProgressIndicator()),
              )
            : DropdownButtonFormField<Provinsi>(
                value: selectedProvinsi,
                decoration: InputDecoration(
                  hintText: widget.provHint,
                  border:
                      OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                  contentPadding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                ),
                items: provinsiList.map((prov) {
                  return DropdownMenuItem(
                    value: prov,
                    child: Text(prov.nama ?? prov.id ?? ''),
                  );
                }).toList(),
                onChanged: (prov) async {
                  selectedProvinsi = prov;
                  widget.onProvinsiChanged(prov);

                  if (prov != null) {
                    await loadKabupaten(prov.id!);
                  } else {
                    // clear kabupaten if no prov selected
                    kabupatenList = [];
                    selectedKabupaten = null;
                    widget.onKabupatenChanged(null);
                    setState(() {});
                  }
                },
              ),

        const SizedBox(height: 12),

        // Kabupaten dropdown
        loadingKab
            ? const SizedBox(
                height: 56,
                child: Center(child: CircularProgressIndicator()),
              )
            : DropdownButtonFormField<Kabupaten>(
                value: selectedKabupaten,
                decoration: InputDecoration(
                  hintText: widget.kabHint,
                  border:
                      OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                  contentPadding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                ),
                items: kabupatenList.map((kab) {
                  return DropdownMenuItem(
                    value: kab,
                    child: Text(kab.nama ?? kab.id ?? ''),
                  );
                }).toList(),
                onChanged: (kab) {
                  selectedKabupaten = kab;
                  widget.onKabupatenChanged(kab);
                  setState(() {});
                },
              ),
      ],
    );
  }
}
