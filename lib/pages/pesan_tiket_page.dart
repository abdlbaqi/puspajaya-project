// lib/pages/pesan_tiket_page.dart
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';

class PesanTiketPage extends StatefulWidget {
  final String asal;
  final String tujuan;

  const PesanTiketPage({
    super.key,
    required this.asal,
    required this.tujuan,
  });

  @override
  State<PesanTiketPage> createState() => _PesanTiketPageState();
}

class _PesanTiketPageState extends State<PesanTiketPage> {
  final _formKey = GlobalKey<FormState>();
  final _namaCtrl = TextEditingController();
  final _hpCtrl = TextEditingController();
  final _jumlahCtrl = TextEditingController(text: "1");

  DateTime? _tanggalBerangkat;
  List<int> _kursiTerpilih = [];
  List<int> _kursiTerpakai = [];
  bool _loadingKursi = true;

  final int totalKursi = 40;

  @override
  void initState() {
    super.initState();
    // Default tanggal besok (atau hari ini +1)
    _tanggalBerangkat = DateTime.now().add(const Duration(days: 1));
    _loadKursiTerpakai();
  }

  Future<void> _loadKursiTerpakai() async {
    if (_tanggalBerangkat == null) return;

    setState(() => _loadingKursi = true);

    try {
      QuerySnapshot snapshot = await FirebaseFirestore.instance
          .collection('pesanan')
          .where('asal', isEqualTo: widget.asal)
          .where('tujuan', isEqualTo: widget.tujuan)
          .where('tanggalBerangkat', isEqualTo: Timestamp.fromDate(_tanggalBerangkat!))
          .get();

      Set<int> terpakai = {};

      for (var doc in snapshot.docs) {
        List<dynamic> kursi = doc['nomorKursi'] ?? [];
        terpakai.addAll(kursi.cast<int>());
      }

      setState(() {
        _kursiTerpakai = terpakai.toList();
        _loadingKursi = false;
      });
    } catch (e) {
      setState(() => _loadingKursi = false);
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Gagal load kursi: $e")));
    }
  }

  int get jumlahPenumpang {
    int? val = int.tryParse(_jumlahCtrl.text);
    return val != null && val > 0 ? val : 1;
  }

  @override
  void dispose() {
    _namaCtrl.dispose();
    _hpCtrl.dispose();
    _jumlahCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFF0B8F3E),
        foregroundColor: Colors.white,
        title: Text("Pesan Tiket", style: GoogleFonts.poppins(fontWeight: FontWeight.w600)),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // RINGKASAN
              Card(
                elevation: 6,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text("Ringkasan Perjalanan", style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.w600)),
                      const Divider(),
                      const SizedBox(height: 10),
                      Row(children: [const Icon(Icons.near_me, color: Colors.green), const SizedBox(width: 10), Expanded(child: Text(widget.asal))]),
                      const SizedBox(height: 10),
                      Row(children: [const Icon(Icons.location_on, color: Colors.red), const SizedBox(width: 10), Expanded(child: Text(widget.tujuan))]),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),

              // DATA PEMESAN
              Text("Data Pemesan", style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.w600)),
              const SizedBox(height: 12),
              TextFormField(
                controller: _namaCtrl,
                decoration: InputDecoration(labelText: "Nama Lengkap", prefixIcon: const Icon(Icons.person), border: OutlineInputBorder(borderRadius: BorderRadius.circular(12))),
                validator: (v) => v?.trim().isEmpty == true ? "Wajib diisi" : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _hpCtrl,
                keyboardType: TextInputType.phone,
                decoration: InputDecoration(labelText: "No. Handphone", prefixIcon: const Icon(Icons.phone), border: OutlineInputBorder(borderRadius: BorderRadius.circular(12))),
                validator: (v) => v?.trim().isEmpty == true ? "Wajib diisi" : null,
              ),
              const SizedBox(height: 24),

              // JUMLAH PENUMPANG (INPUT BEBAS)
              Text("Jumlah Penumpang", style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.w600)),
              const SizedBox(height: 12),
              TextFormField(
                controller: _jumlahCtrl,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText: "Masukkan jumlah penumpang",
                  prefixIcon: const Icon(Icons.people),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                ),
                validator: (v) {
                  int? val = int.tryParse(v ?? "");
                  if (val == null || val < 1) return "Minimal 1 orang";
                  if (val > totalKursi - _kursiTerpakai.length) return "Tidak cukup kursi tersedia";
                  return null;
                },
              ),
              const SizedBox(height: 30),

              // TANGGAL KEBERANGKATAN
              ListTile(
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12), side: BorderSide(color: Colors.grey.shade300)),
                leading: const Icon(Icons.calendar_today, color: Color(0xFF0B8F3E)),
                title: Text(
                  _tanggalBerangkat == null ? "Pilih Tanggal Keberangkatan" : DateFormat('EEEE, dd MMMM yyyy', 'id_ID').format(_tanggalBerangkat!),
                  style: GoogleFonts.poppins(fontSize: 16),
                ),
                trailing: const Icon(Icons.arrow_drop_down),
                onTap: () async {
                  DateTime? picked = await showDatePicker(
                    context: context,
                    initialDate: DateTime.now().add(const Duration(days: 1)),
                    firstDate: DateTime.now(),
                    lastDate: DateTime.now().add(const Duration(days: 90)),
                    locale: const Locale('id', 'ID'),
                  );
                  if (picked != null) {
                    setState(() {
                      _tanggalBerangkat = picked;
                      _kursiTerpilih.clear(); // reset kursi kalau tanggal berubah
                      _loadKursiTerpakai(); // reload kursi terpakai untuk tanggal baru
                    });
                  }
                },
              ),
              const SizedBox(height: 30),

              // PILIH KURSI
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text("Pilih Kursi", style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.w600)),
                  Text("${_kursiTerpilih.length} / ${jumlahPenumpang} dipilih", style: GoogleFonts.poppins(color: _kursiTerpilih.length == jumlahPenumpang ? Colors.green : Colors.orange)),
                ],
              ),
              const SizedBox(height: 16),

              if (_loadingKursi)
                const Center(child: CircularProgressIndicator())
              else
                Wrap(
                  spacing: 14,
                  runSpacing: 14,
                  alignment: WrapAlignment.center,
                  children: List.generate(totalKursi, (index) {
                    final int nomor = index + 1;
                    final bool sudahDipesan = _kursiTerpakai.contains(nomor);
                    final bool dipilih = _kursiTerpilih.contains(nomor);

                    return GestureDetector(
                      onTap: sudahDipesan ? null : () {
                        setState(() {
                          if (dipilih) {
                            _kursiTerpilih.remove(nomor);
                          } else if (_kursiTerpilih.length < jumlahPenumpang) {
                            _kursiTerpilih.add(nomor);
                          } else {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text("Sudah cukup! Pilih tepat $jumlahPenumpang kursi")),
                            );
                          }
                        });
                      },
                      child: Container(
                        width: 64,
                        height: 64,
                        decoration: BoxDecoration(
                          color: sudahDipesan ? Colors.grey[400] : (dipilih ? const Color(0xFF0B8F3E) : Colors.white),
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: Colors.grey.shade600, width: 2),
                          boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 6, offset: Offset(0, 3))],
                        ),
                        child: Center(
                          child: Text(
                            "$nomor",
                            style: GoogleFonts.poppins(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: sudahDipesan ? Colors.white70 : (dipilih ? Colors.white : Colors.black87),
                            ),
                          ),
                        ),
                      ),
                    );
                  }),
                ),

              const SizedBox(height: 40),

              // TOMBOL PESAN
              SizedBox(
                width: double.infinity,
                height: 56,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF0B8F3E),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    elevation: 8,
                  ),
                  onPressed: () async {
                    if (!_formKey.currentState!.validate() || _tanggalBerangkat == null || _kursiTerpilih.length != jumlahPenumpang) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text("Lengkapi data & pilih tepat jumlah kursi!")),
                      );
                      return;
                    }

                    try {
                      await FirebaseFirestore.instance.collection('pesanan').add({
                        'uid': FirebaseAuth.instance.currentUser?.uid ?? 'guest',
                        'nama': _namaCtrl.text.trim(),
                        'hp': _hpCtrl.text.trim(),
                        'asal': widget.asal,
                        'tujuan': widget.tujuan,
                        'tanggalBerangkat': Timestamp.fromDate(_tanggalBerangkat!),
                        'jumlahPenumpang': jumlahPenumpang,
                        'nomorKursi': _kursiTerpilih,
                        'tanggalPesan': FieldValue.serverTimestamp(),
                      });

                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text("Tiket berhasil dipesan! 🎉")),
                      );
                      Navigator.pop(context);
                    } catch (e) {
                      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Error: $e")));
                    }
                  },
                  child: Text(
                    "Pesan Tiket ($jumlahPenumpang Orang)",
                    style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.w600, color: Colors.white),
                  ),
                ),
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }
}