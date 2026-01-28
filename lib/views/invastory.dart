import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class DetailFormScreen extends StatefulWidget {
  final String slotId;
  final Map<String, dynamic> slotData;
  final String nim;
  final String nama;

  const DetailFormScreen({
    super.key,
    required this.slotId,
    required this.slotData,
    required this.nim,
    required this.nama,
  });

  @override
  State<DetailFormScreen> createState() => _DetailFormScreenState();
}

class _DetailFormScreenState extends State<DetailFormScreen> {
  final _topikController = TextEditingController();
  bool _isLoading = false;

  Future<void> _submitBooking() async {
    if (_topikController.text.trim().isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("Topik wajib diisi")));
      return;
    }

    if (widget.slotData['kuota'] <= 0) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("Maaf, kuota sudah penuh")));
      return;
    }

    setState(() => _isLoading = true);

    try {
      // 1. Simpan data booking
      await FirebaseFirestore.instance.collection('bookings_konsultasi').add({
        'slot_id': widget.slotId,
        'nim': widget.nim,
        'nama': widget.nama,
        'dosen_nama': widget.slotData['dosen'],
        'topik': _topikController.text.trim(),
        'status': 'Menunggu Konfirmasi',
        'waktu_booking': FieldValue.serverTimestamp(),
      });

      // 2. Kurangi kuota pada slot
      await FirebaseFirestore.instance
          .collection('slots_konsultasi')
          .doc(widget.slotId)
          .update({'kuota': FieldValue.increment(-1)});

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("Booking berhasil dikirim!"),
            backgroundColor: Colors.green,
          ),
        );
        Navigator.pop(context);
      }
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Gagal: $e")));
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Form Konsultasi")),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "Dosen: ${widget.slotData['dosen']}",
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            Text(
              "Jadwal: ${widget.slotData['hari']} (${widget.slotData['jam']})",
            ),
            const Divider(height: 30),
            const Text("Apa topik yang ingin Anda konsultasikan?"),
            const SizedBox(height: 10),
            TextField(
              controller: _topikController,
              decoration: const InputDecoration(
                border: OutlineInputBorder(),
                hintText: "Contoh: Konsultasi Skripsi Bab 1",
              ),
              maxLines: 3,
            ),
            const SizedBox(height: 20),
            _isLoading
                ? const Center(child: CircularProgressIndicator())
                : ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      minimumSize: const Size(double.infinity, 50),
                    ),
                    onPressed: _submitBooking,
                    child: const Text("KIRIM PENGAJUAN"),
                  ),
          ],
        ),
      ),
    );
  }
}
