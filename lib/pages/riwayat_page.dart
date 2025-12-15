
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';

class RiwayatPage extends StatelessWidget {
  const RiwayatPage({super.key});

  @override
  Widget build(BuildContext context) {
    final String? uid = FirebaseAuth.instance.currentUser?.uid ?? 'guest';

    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFF0B8F3E),
        foregroundColor: Colors.white,
        title: Text("Riwayat Pesanan", style: GoogleFonts.poppins(fontWeight: FontWeight.w600)),
        elevation: 0,
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('pesanan')
            .where('uid', isEqualTo: uid)
            .orderBy('tanggalPesan', descending: true)
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(child: Text("Error: ${snapshot.error}"));
          }

          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator(color: Color(0xFF0B8F3E)));
          }

          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.history, size: 80, color: Colors.grey[400]),
                  const SizedBox(height: 16),
                  Text("Belum ada riwayat pesanan", style: GoogleFonts.poppins(fontSize: 18, color: Colors.grey[600])),
                  const SizedBox(height: 8),
                  Text("Pesan tiket pertama kamu sekarang!", style: GoogleFonts.poppins(color: Colors.grey)),
                ],
              ),
            );
          }

          final pesananList = snapshot.data!.docs;

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: pesananList.length,
            itemBuilder: (context, index) {
              final data = pesananList[index].data() as Map<String, dynamic>;
              final Timestamp tsTanggal = data['tanggalBerangkat'] as Timestamp;
              final DateTime tanggalBerangkat = tsTanggal.toDate();
              final List<dynamic> kursi = data['nomorKursi'] ?? [];
              final int jumlah = data['jumlahPenumpang'] ?? 1;

              return Card(
                elevation: 4,
                margin: const EdgeInsets.only(bottom: 12),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text("Pesanan ${index + 1}", style: GoogleFonts.poppins(fontWeight: FontWeight.w600, fontSize: 16)),
                          Chip(
                            label: Text("$jumlah Orang", style: GoogleFonts.poppins(fontSize: 12, color: Colors.white)),
                            backgroundColor: const Color(0xFF0B8F3E),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Row(children: [const Icon(Icons.near_me, color: Colors.green, size: 20), const SizedBox(width: 8), Expanded(child: Text(data['asal'], style: GoogleFonts.poppins(fontSize: 15)))]),
                      const SizedBox(height: 6),
                      Row(children: [const Icon(Icons.location_on, color: Colors.red, size: 20), const SizedBox(width: 8), Expanded(child: Text(data['tujuan'], style: GoogleFonts.poppins(fontSize: 15)))]),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          const Icon(Icons.calendar_today, size: 18),
                          const SizedBox(width: 8),
                          Text(DateFormat('EEEE, dd MMMM yyyy', 'id_ID').format(tanggalBerangkat), style: GoogleFonts.poppins(fontWeight: FontWeight.w500)),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          const Icon(Icons.event_seat, size: 18),
                          const SizedBox(width: 8),
                          Text("Kursi: ${kursi.join(', ')}", style: GoogleFonts.poppins(fontWeight: FontWeight.w500)),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          const Icon(Icons.person, size: 18),
                          const SizedBox(width: 8),
                          Text(data['nama'], style: GoogleFonts.poppins()),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}