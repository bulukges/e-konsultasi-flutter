import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'invastory.dart';
import 'login_view.dart';

class DashboardSwitcher extends StatelessWidget {
  final String userId;
  final String nama;
  final String role;

  const DashboardSwitcher({
    super.key,
    required this.userId,
    required this.nama,
    required this.role,
  });

  @override
  Widget build(BuildContext context) {
    // Stream User agar perubahan Profil langsung terupdate (Level A)
    return StreamBuilder<DocumentSnapshot>(
      stream: FirebaseFirestore.instance.collection('users').doc(FirebaseAuth.instance.currentUser?.uid).snapshots(),
      builder: (context, snapshot) {
        String currentNama = nama;
        String currentId = userId;
        
        if (snapshot.hasData && snapshot.data!.exists) {
          var data = snapshot.data!.data() as Map<String, dynamic>;
          currentNama = data['nama'] ?? nama;
          currentId = data['nomor_induk'] ?? userId;
        }

        return role == 'Dosen'
            ? DosenMainPage(nip: currentId, nama: currentNama)
            : MahasiswaMainPage(nim: currentId, nama: currentNama);
      },
    );
  }
}

// ==========================================
// HALAMAN DOSEN
// ==========================================
class DosenMainPage extends StatefulWidget {
  final String nip;
  final String nama;
  const DosenMainPage({super.key, required this.nip, required this.nama});

  @override
  State<DosenMainPage> createState() => _DosenMainPageState();
}

class _DosenMainPageState extends State<DosenMainPage> {
  // LOGIKA LOGOUT
  void _handleLogout() async {
    await FirebaseAuth.instance.signOut();
    if (mounted) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const LoginScreen()),
      );
    }
  }

  // --- FITUR 1: KELOLA SLOT (CRUD) ---
  void _showSlotDialog({DocumentSnapshot? doc}) {
    final formKey = GlobalKey<FormState>();
    final hariCtrl = TextEditingController(text: doc != null ? doc['hari'] : '');
    final jamCtrl = TextEditingController(text: doc != null ? doc['jam'] : '');
    final kuotaCtrl = TextEditingController(text: doc != null ? doc['kuota'].toString() : '');

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(doc == null ? "Tambah Jadwal" : "Edit Jadwal"),
        content: Form(
          key: formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: hariCtrl,
                decoration: const InputDecoration(labelText: "Hari (cth: Senin)"),
                validator: (v) => v!.isEmpty ? "Wajib diisi" : null,
              ),
              TextFormField(
                controller: jamCtrl,
                decoration: const InputDecoration(labelText: "Jam (cth: 09.00 - 11.00)"),
                validator: (v) => v!.isEmpty ? "Wajib diisi" : null,
              ),
              TextFormField(
                controller: kuotaCtrl,
                decoration: const InputDecoration(labelText: "Kuota"),
                keyboardType: TextInputType.number,
                validator: (v) => v!.isEmpty ? "Wajib diisi" : null,
              ),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text("Batal")),
          ElevatedButton(
            onPressed: () async {
              if (formKey.currentState!.validate()) {
                if (doc == null) {
                  // CREATE
                  await FirebaseFirestore.instance.collection('slots_konsultasi').add({
                    'nip': widget.nip,
                    'dosen': widget.nama,
                    'hari': hariCtrl.text,
                    'jam': jamCtrl.text,
                    'kuota': int.parse(kuotaCtrl.text),
                    'status': 'Tersedia',
                    'created_at': FieldValue.serverTimestamp(),
                  });
                } else {
                  // UPDATE
                  await FirebaseFirestore.instance.collection('slots_konsultasi').doc(doc.id).update({
                    'hari': hariCtrl.text,
                    'jam': jamCtrl.text,
                    'kuota': int.parse(kuotaCtrl.text),
                  });
                }
                if (mounted) Navigator.pop(context);
              }
            },
            child: const Text("Simpan"),
          ),
        ],
      ),
    );
  }

  // --- FITUR 2: INPUT CATATAN HASIL KONSULTASI ---
  void _showNoteDialog(String bookingId, String currentNote) {
    final noteCtrl = TextEditingController(text: currentNote);
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text("Hasil Konsultasi"),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text("Berikan catatan untuk mahasiswa:"),
            const SizedBox(height: 10),
            TextField(
              controller: noteCtrl,
              maxLines: 4,
              decoration: const InputDecoration(
                border: OutlineInputBorder(),
                hintText: "Masukkan saran atau hasil konsultasi...",
              ),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text("Batal")),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.indigo, foregroundColor: Colors.white),
            onPressed: () async {
              // UPDATE Booking: Isi Catatan & Ubah Status jadi 'Selesai'
              await FirebaseFirestore.instance.collection('bookings_konsultasi').doc(bookingId).update({
                'catatan': noteCtrl.text,
                'status': 'Selesai',
              });
              if (mounted) Navigator.pop(ctx);
              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Catatan berhasil disimpan.")));
            },
            child: const Text("Simpan & Selesai"),
          ),
        ],
      ),
    );
  }

  void _deleteSlot(String docId) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text("Hapus Jadwal?"),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text("Batal")),
          TextButton(
            onPressed: () async {
              await FirebaseFirestore.instance.collection('slots_konsultasi').doc(docId).delete();
              if (mounted) Navigator.pop(ctx);
            },
            child: const Text("Hapus", style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text("Panel Dosen", style: TextStyle(fontSize: 18)),
              Text(widget.nama, style: const TextStyle(fontSize: 14)),
            ],
          ),
          backgroundColor: Colors.indigo,
          foregroundColor: Colors.white,
          actions: [
            IconButton(onPressed: _handleLogout, icon: const Icon(Icons.logout)),
          ],
          bottom: const TabBar(
            indicatorColor: Colors.white,
            labelColor: Colors.white,
            unselectedLabelColor: Colors.white70,
            tabs: [
              Tab(text: "Kelola Jadwal", icon: Icon(Icons.edit_calendar)),
              Tab(text: "Permintaan Masuk", icon: Icon(Icons.notifications_active)),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            _buildKelolaJadwal(),
            _buildDaftarBooking(),
          ],
        ),
        floatingActionButton: FloatingActionButton(
          onPressed: () => _showSlotDialog(),
          backgroundColor: Colors.indigo,
          child: const Icon(Icons.add, color: Colors.white),
        ),
      ),
    );
  }

  Widget _buildKelolaJadwal() {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance.collection('slots_konsultasi').where('nip', isEqualTo: widget.nip).snapshots(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
        var docs = snapshot.data!.docs;
        if (docs.isEmpty) return const Center(child: Text("Belum ada jadwal dibuat."));
        
        return ListView.builder(
          itemCount: docs.length,
          itemBuilder: (context, index) {
            var doc = docs[index];
            var data = doc.data() as Map<String, dynamic>;
            return Card(
              margin: const EdgeInsets.all(8),
              child: ListTile(
                leading: CircleAvatar(
                  backgroundColor: Colors.indigo.shade100,
                  child: Text(data['hari'].toString().substring(0, 1)),
                ),
                title: Text("${data['hari']} - ${data['jam']}"),
                subtitle: Text("Kuota: ${data['kuota']}"),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(icon: const Icon(Icons.edit, color: Colors.blue), onPressed: () => _showSlotDialog(doc: doc)),
                    IconButton(icon: const Icon(Icons.delete, color: Colors.red), onPressed: () => _deleteSlot(doc.id)),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildDaftarBooking() {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance
          .collection('bookings_konsultasi')
          .where('dosen_nama', isEqualTo: widget.nama) // Memfilter booking berdasarkan Nama Dosen
          .snapshots(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
        var docs = snapshot.data!.docs;
        if (docs.isEmpty) return const Center(child: Text("Belum ada permintaan konsultasi."));

        return ListView.builder(
          itemCount: docs.length,
          itemBuilder: (context, index) {
            var doc = docs[index];
            var data = doc.data() as Map<String, dynamic>;
            bool isSelesai = data['status'] == 'Selesai';

            return Card(
              color: isSelesai ? Colors.green.shade50 : Colors.white,
              margin: const EdgeInsets.all(8),
              child: Padding(
                padding: const EdgeInsets.all(12.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(data['nama'] ?? 'Mahasiswa', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: isSelesai ? Colors.green : Colors.orange,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(data['status'], style: const TextStyle(color: Colors.white, fontSize: 12)),
                        ),
                      ],
                    ),
                    const Divider(),
                    Text("Topik: ${data['topik']}"),
                    const SizedBox(height: 8),
                    if (isSelesai && data['catatan'] != null)
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(color: Colors.white, border: Border.all(color: Colors.grey.shade300), borderRadius: BorderRadius.circular(4)),
                        child: Text("Catatan Anda: ${data['catatan']}", style: const TextStyle(fontStyle: FontStyle.italic)),
                      ),
                    const SizedBox(height: 10),
                    Align(
                      alignment: Alignment.centerRight,
                      child: ElevatedButton.icon(
                        icon: const Icon(Icons.rate_review, size: 18),
                        label: Text(isSelesai ? "Edit Catatan" : "Beri Catatan & Selesai"),
                        onPressed: () => _showNoteDialog(doc.id, data['catatan'] ?? ''),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.indigo,
                          foregroundColor: Colors.white,
                        ),
                      ),
                    )
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }
}

// ==========================================
// HALAMAN MAHASISWA
// ==========================================
class MahasiswaMainPage extends StatefulWidget {
  final String nim;
  final String nama;
  const MahasiswaMainPage({super.key, required this.nim, required this.nama});

  @override
  State<MahasiswaMainPage> createState() => _MahasiswaMainPageState();
}

class _MahasiswaMainPageState extends State<MahasiswaMainPage> {
  String _searchKeyword = "";

  void _handleLogout() async {
    await FirebaseAuth.instance.signOut();
    if (mounted) {
      Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const LoginScreen()));
    }
  }

  void _showEditProfile() {
    final namaCtrl = TextEditingController(text: widget.nama);
    final nimCtrl = TextEditingController(text: widget.nim);

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Edit Profil"),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: namaCtrl, decoration: const InputDecoration(labelText: "Nama Lengkap")),
            TextField(controller: nimCtrl, decoration: const InputDecoration(labelText: "NIM")),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text("Batal")),
          ElevatedButton(
            onPressed: () async {
              await FirebaseFirestore.instance.collection('users').doc(FirebaseAuth.instance.currentUser!.uid).update({
                'nama': namaCtrl.text,
                'nomor_induk': nimCtrl.text,
              });
              if (mounted) Navigator.pop(context);
            },
            child: const Text("Simpan"),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: Text("Halo, ${widget.nama.split(' ')[0]}"),
          backgroundColor: Colors.teal,
          foregroundColor: Colors.white,
          actions: [IconButton(onPressed: _handleLogout, icon: const Icon(Icons.logout))],
          bottom: const TabBar(
            indicatorColor: Colors.white,
            labelColor: Colors.white,
            unselectedLabelColor: Colors.white70,
            tabs: [
              Tab(text: "Jadwal", icon: Icon(Icons.search)),
              Tab(text: "Riwayat", icon: Icon(Icons.history)),
              Tab(text: "Profil", icon: Icon(Icons.person)),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            _buildJadwalDosen(),
            _buildRiwayatBooking(),
            _buildProfilPage(),
          ],
        ),
      ),
    );
  }

  Widget _buildJadwalDosen() {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(12.0),
          child: TextField(
            decoration: InputDecoration(
              hintText: "Cari nama dosen...",
              prefixIcon: const Icon(Icons.search),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
              filled: true,
              fillColor: Colors.grey[100],
            ),
            onChanged: (val) => setState(() => _searchKeyword = val.toLowerCase()),
          ),
        ),
        Expanded(
          child: StreamBuilder<QuerySnapshot>(
            stream: FirebaseFirestore.instance.collection('slots_konsultasi').snapshots(),
            builder: (context, snapshot) {
              if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
              var docs = snapshot.data!.docs;
              var filteredDocs = docs.where((doc) {
                var data = doc.data() as Map<String, dynamic>;
                return data['dosen'].toString().toLowerCase().contains(_searchKeyword);
              }).toList();

              if (filteredDocs.isEmpty) return Center(child: Text("Dosen '$_searchKeyword' tidak ditemukan."));

              return ListView.builder(
                itemCount: filteredDocs.length,
                itemBuilder: (context, index) {
                  var data = filteredDocs[index].data() as Map<String, dynamic>;
                  return Card(
                    margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                    child: ListTile(
                      leading: const Icon(Icons.school, color: Colors.teal),
                      title: Text(data['dosen'], style: const TextStyle(fontWeight: FontWeight.bold)),
                      subtitle: Text("${data['hari']} (${data['jam']})\nSisa Kuota: ${data['kuota']}"),
                      isThreeLine: true,
                      trailing: ElevatedButton(
                        style: ElevatedButton.styleFrom(backgroundColor: data['kuota'] > 0 ? Colors.teal : Colors.grey, foregroundColor: Colors.white),
                        onPressed: data['kuota'] > 0 
                          ? () => Navigator.push(context, MaterialPageRoute(builder: (_) => DetailFormScreen(
                              slotId: filteredDocs[index].id,
                              slotData: data,
                              nim: widget.nim,
                              nama: widget.nama,
                            )))
                          : null,
                        child: Text(data['kuota'] > 0 ? "Booking" : "Penuh"),
                      ),
                    ),
                  );
                },
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildRiwayatBooking() {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance.collection('bookings_konsultasi').where('nim', isEqualTo: widget.nim).snapshots(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
        var docs = snapshot.data!.docs;
        if (docs.isEmpty) return const Center(child: Text("Belum ada riwayat booking"));

        return ListView.builder(
          itemCount: docs.length,
          itemBuilder: (context, index) {
            var data = docs[index].data() as Map<String, dynamic>;
            bool isSelesai = data['status'] == 'Selesai';
            
            return Card(
              margin: const EdgeInsets.all(8),
              child: Padding(
                padding: const EdgeInsets.all(12.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(data['dosen_nama'] ?? 'Dosen', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                        Text(data['status'], style: TextStyle(color: isSelesai ? Colors.green : Colors.orange, fontWeight: FontWeight.bold)),
                      ],
                    ),
                    const SizedBox(height: 5),
                    Text("Topik: ${data['topik']}"),
                    if (isSelesai && data['catatan'] != null) ...[
                      const Divider(),
                      const Text("Catatan Dosen:", style: TextStyle(fontWeight: FontWeight.bold, color: Colors.indigo)),
                      Text(data['catatan']),
                    ],
                    if (!isSelesai)
                      Align(
                        alignment: Alignment.centerRight,
                        child: TextButton.icon(
                          onPressed: () => _showDeleteDialog(docs[index].id, data['slot_id']),
                          icon: const Icon(Icons.delete, color: Colors.red, size: 16),
                          label: const Text("Batalkan", style: TextStyle(color: Colors.red)),
                        ),
                      )
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildProfilPage() {
    return Center(
      child: Card(
        margin: const EdgeInsets.all(20),
        child: Padding(
          padding: const EdgeInsets.all(30),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const CircleAvatar(radius: 50, backgroundColor: Colors.teal, child: Icon(Icons.person, size: 50, color: Colors.white)),
              const SizedBox(height: 20),
              Text(widget.nama, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
              Text(widget.nim, style: const TextStyle(fontSize: 16, color: Colors.grey)),
              const SizedBox(height: 20),
              ElevatedButton.icon(onPressed: _showEditProfile, icon: const Icon(Icons.edit), label: const Text("Edit Profil")),
            ],
          ),
        ),
      ),
    );
  }

  void _showDeleteDialog(String bookingId, String slotId) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text("Batalkan Booking?"),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text("Tidak")),
          TextButton(
            onPressed: () async {
              await FirebaseFirestore.instance.collection('bookings_konsultasi').doc(bookingId).delete();
              await FirebaseFirestore.instance.collection('slots_konsultasi').doc(slotId).update({'kuota': FieldValue.increment(1)});
              if (mounted) Navigator.pop(ctx);
            },
            child: const Text("Ya, Batalkan"),
          ),
        ],
      ),
    );
  }
}