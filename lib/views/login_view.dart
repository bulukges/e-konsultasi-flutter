import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart'; // Import Baru
import 'home.dart';

class LoginScreen extends StatelessWidget {
  const LoginScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            colors: [Colors.indigo.shade900, Colors.indigo.shade600],
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.school, size: 80, color: Colors.white),
            const SizedBox(height: 20),
            const Text(
              "E-Konsultasi",
              style: TextStyle(
                color: Colors.white,
                fontSize: 32,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 40),
            _roleBtn(
              context,
              "Dosen",
              Colors.white,
              Colors.indigo,
              const AuthPage(role: "Dosen"),
            ),
            const SizedBox(height: 15),
            _roleBtn(
              context,
              "Mahasiswa",
              Colors.white,
              Colors.teal,
              const AuthPage(role: "Mahasiswa"),
            ),
          ],
        ),
      ),
    );
  }

  Widget _roleBtn(
    BuildContext context,
    String label,
    Color bg,
    Color text,
    Widget page,
  ) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 50),
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: bg,
          foregroundColor: text,
          minimumSize: const Size(double.infinity, 55),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        onPressed: () =>
            Navigator.push(context, MaterialPageRoute(builder: (_) => page)),
        child: Text(
          "Masuk sebagai $label",
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
    );
  }
}

class AuthPage extends StatefulWidget {
  final String role;
  const AuthPage({super.key, required this.role});

  @override
  State<AuthPage> createState() => _AuthPageState();
}

class _AuthPageState extends State<AuthPage> {
  final _formKey = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _pass = TextEditingController();
  final _id = TextEditingController(); // NIP atau NIM
  final _nama = TextEditingController();
  bool _isLogin = true;
  bool _isLoading = false;

  // FUNGSI SUBMIT BARU DENGAN FIREBASE AUTH
  void _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isLoading = true);

    try {
      if (_isLogin) {
        // --- LOGIKA LOGIN ---
        // 1. Sign In ke Firebase Auth
        UserCredential userCredential = await FirebaseAuth.instance
            .signInWithEmailAndPassword(
              email: _email.text.trim(),
              password: _pass.text.trim(),
            );

        // 2. Ambil data profil dari Firestore menggunakan UID
        var userDoc = await FirebaseFirestore.instance
            .collection('users')
            .doc(userCredential.user!.uid)
            .get();

        if (userDoc.exists) {
          var data = userDoc.data()!;

          // 3. Validasi apakah role sesuai
          if (data['role'] == widget.role) {
            _goHome(data['nomor_induk'], data['nama'], data['role']);
          } else {
            await FirebaseAuth.instance.signOut();
            throw "Role tidak sesuai. Akun ini terdaftar sebagai ${data['role']}.";
          }
        } else {
          throw "Data profil tidak ditemukan.";
        }
      } else {
        // --- LOGIKA DAFTAR ---
        // 1. Buat User di Firebase Auth
        UserCredential userCredential = await FirebaseAuth.instance
            .createUserWithEmailAndPassword(
              email: _email.text.trim(),
              password: _pass.text.trim(),
            );

        // 2. Simpan profil lengkap ke Firestore dengan UID sebagai ID Dokumen
        await FirebaseFirestore.instance
            .collection('users')
            .doc(userCredential.user!.uid)
            .set({
              'uid': userCredential.user!.uid,
              'email': _email.text.trim(),
              'nama': _nama.text.trim(),
              'nomor_induk': _id.text.trim(),
              'role': widget.role,
              'createdAt': FieldValue.serverTimestamp(),
            });

        setState(() => _isLogin = true);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("Pendaftaran Berhasil! Silakan Login."),
            backgroundColor: Colors.green,
          ),
        );
      }
    } on FirebaseAuthException catch (e) {
      // Error handling spesifik Firebase
      String msg = "Terjadi kesalahan";
      if (e.code == 'user-not-found')
        msg = "Email tidak ditemukan.";
      else if (e.code == 'wrong-password')
        msg = "Password salah.";
      else if (e.code == 'email-already-in-use')
        msg = "Email sudah digunakan.";
      else if (e.code == 'weak-password')
        msg = "Password minimal 6 karakter.";

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(msg), backgroundColor: Colors.red));
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString()), backgroundColor: Colors.red),
      );
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _goHome(String id, String nama, String role) {
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(
        builder: (_) => DashboardSwitcher(userId: id, nama: nama, role: role),
      ),
      (r) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("${_isLogin ? 'Login' : 'Daftar'} ${widget.role}"),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            if (!_isLogin)
              TextFormField(
                controller: _nama,
                decoration: const InputDecoration(
                  labelText: "Nama Lengkap",
                  border: OutlineInputBorder(),
                ),
                validator: (v) => v!.isEmpty ? "Nama wajib diisi" : null,
              ),
            const SizedBox(height: 10),
            TextFormField(
              controller: _id,
              decoration: InputDecoration(
                labelText: widget.role == "Dosen" ? "NIP" : "NIM",
                border: const OutlineInputBorder(),
              ),
              validator: (v) => v!.isEmpty ? "ID wajib diisi" : null,
            ),
            const SizedBox(height: 10),
            TextFormField(
              controller: _email,
              decoration: const InputDecoration(
                labelText: "Email",
                border: OutlineInputBorder(),
              ),
              validator: (v) => v!.isEmpty ? "Email wajib diisi" : null,
            ),
            const SizedBox(height: 10),
            TextFormField(
              controller: _pass,
              decoration: const InputDecoration(
                labelText: "Password",
                border: OutlineInputBorder(),
              ),
              obscureText: true,
              validator: (v) => v!.length < 6 ? "Minimal 6 karakter" : null,
            ),
            const SizedBox(height: 20),
            _isLoading
                ? const Center(child: CircularProgressIndicator())
                : ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      minimumSize: const Size(double.infinity, 50),
                    ),
                    onPressed: _submit,
                    child: Text(_isLogin ? "MASUK" : "DAFTAR"),
                  ),
            TextButton(
              onPressed: () => setState(() => _isLogin = !_isLogin),
              child: Text(
                _isLogin
                    ? "Belum punya akun? Daftar"
                    : "Sudah punya akun? Login",
              ),
            ),
          ],
        ),
      ),
    );
  }
}
