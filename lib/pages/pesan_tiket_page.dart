// screens/pesan_tiket_page.dart
import 'package:flutter/material.dart';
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFF0B8F3E),
        title: Text("Pesan Tiket", style: GoogleFonts.poppins(color: Colors.white)),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Ringkasan Perjalanan
              Card(
                elevation: 4,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text("Ringkasan Perjalanan", style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.w600)),
                      const Divider(),
                      const SizedBox(height: 8),
                      Text("Asal :", style: GoogleFonts.poppins(fontWeight: FontWeight.w500)),
                      Text(widget.asal, style: GoogleFonts.poppins(fontSize: 15)),
                      const SizedBox(height: 12),
                      Text("Tujuan :", style: GoogleFonts.poppins(fontWeight: FontWeight.w500)),
                      Text(widget.tujuan, style: GoogleFonts.poppins(fontSize: 15)),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),

              // Form Pemesanan
              Text("Data Pemesan", style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.w600)),
              const SizedBox(height: 12),

              TextFormField(
                controller: _namaCtrl,
                decoration: InputDecoration(
                  labelText: "Nama Lengkap",
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                ),
                validator: (v) => v?.isEmpty == true ? "Nama wajib diisi" : null,
              ),
              const SizedBox(height: 16),

              TextFormField(
                controller: _hpCtrl,
                keyboardType: TextInputType.phone,
                decoration: InputDecoration(
                  labelText: "No. Handphone",
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                ),
                validator: (v) => v?.isEmpty == true ? "No HP wajib diisi" : null,
              ),
              const SizedBox(height: 16),

              TextFormField(
                controller: _jumlahCtrl,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText: "Jumlah Penumpang",
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                ),
                validator: (v) {
                  if (v?.isEmpty == true) return "Wajib diisi";
                  if (int.tryParse(v!) == null || int.parse(v) < 1) return "Minimal 1 penumpang";
                  return null;
                },
              ),
              const SizedBox(height: 16),

              // Pilih Tanggal Berangkat
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(
                  _tanggalBerangkat == null
                      ? "Pilih Tanggal Keberangkatan"
                      : "Tanggal: ${DateFormat('dd MMMM yyyy', 'id_ID').format(_tanggalBerangkat!)}",
                  style: GoogleFonts.poppins(),
                ),
                trailing: const Icon(Icons.calendar_today),
                onTap: () async {
                  DateTime? picked = await showDatePicker(
                    context: context,
                    initialDate: DateTime.now(),
                    firstDate: DateTime.now(),
                    lastDate: DateTime.now().add(const Duration(days: 90)),
                    locale: const Locale('id', 'ID'),
                  );
                  if (picked != null) {
                    setState(() => _tanggalBerangkat = picked);
                  }
                },
              ),
              const SizedBox(height: 30),

              // Tombol Pesan
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF0B8F3E),
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                  onPressed: () {
                    if (_formKey.currentState!.validate() && _tanggalBerangkat != null) {
                      // Di sini kamu bisa simpan ke Firebase, Hive, atau API
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text("Tiket berhasil dipesan!")),
                      );

                      // Contoh simpan ke list sementara (bisa diganti dengan database)
                      // pesananList.add(Pesanan(...));

                      Navigator.pop(context); // kembali ke home
                    } else if (_tanggalBerangkat == null) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text("Pilih tanggal keberangkatan")),
                      );
                    }
                  },
                  child: Text(
                    "Pesan Tiket Sekarang",
                    style: GoogleFonts.poppins(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w600),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}