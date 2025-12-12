import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:intl/intl.dart';
import 'package:google_fonts/google_fonts.dart';

class RiwayatPage extends StatelessWidget {
  const RiwayatPage({super.key});

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    return Scaffold(
      appBar: AppBar(title: const Text("Riwayat Pesanan")),
      body: StreamBuilder(
        stream: FirebaseFirestore.instance
            .collection('pesanan')
            .where('uid', isEqualTo: user?.uid ?? 'anonim')
            .orderBy('tanggalPesan', descending: true)
            .snapshots(),
        builder: (context, AsyncSnapshot<QuerySnapshot> snapshot) {
          if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());

          if (snapshot.data!.docs.isEmpty) {
            return const Center(child: Text("Belum ada riwayat pesanan"));
          }

          return ListView.builder(
            padding: const EdgeInsets.all(12),
            itemCount: snapshot.data!.docs.length,
            itemBuilder: (ctx, i) {
              var data = snapshot.data!.docs[i].data() as Map<String, dynamic>;
              DateTime tgl = (data['tanggalBerangkat'] as Timestamp).toDate();

              return Card(
                child: ListTile(
                  title: Text("${data['asal']} → ${data['tujuan']}"),
                  subtitle: Text("Kursi: ${data['nomorKursi'].join(', ')}\n${DateFormat('dd MMM yyyy', 'id_ID').format(tgl)} • ${data['nama']}"),
                  trailing: const Icon(Icons.confirmation_number, color: Colors.green),
                ),
              );
            },
          );
        },
      ),
    );
  }
}