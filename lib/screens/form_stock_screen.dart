import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../models/logistik_model.dart';
import '../providers/logistik_provider.dart';

class FormStockScreen extends StatefulWidget {
  const FormStockScreen({super.key});

  @override
  State<FormStockScreen> createState() => _FormStockScreenState();
}

class _FormStockScreenState extends State<FormStockScreen> {
  final TextEditingController namaController = TextEditingController();
  final TextEditingController jumlahController = TextEditingController();
  final TextEditingController kategoriController = TextEditingController();
  final TextEditingController lokasiController = TextEditingController();
  final TextEditingController keteranganController = TextEditingController();
  final TextEditingController tanggalController = TextEditingController();

  // 🔥 SATUAN
  String selectedSatuan = 'kg';
  final List<String> satuanList = ['kg', 'box', 'pcs', 'liter'];

  // 🔥 STEP 4.1 — POS TUJUAN
  String? selectedPostId;

  final formKey = GlobalKey<FormState>();

  Future<void> pilihTanggal(BuildContext context) async {
    DateTime? pilih = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
    );

    if (pilih != null) {
      tanggalController.text = DateFormat('yyyy-MM-dd').format(pilih);
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<LogistikProvider>(context, listen: false);
    final evacPosts = provider.evacPosts; // 🔥 daftar pos evakuasi

    return Scaffold(
      appBar: AppBar(
        title: const Text("Tambah Data Logistik"),
        backgroundColor: Colors.green,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: formKey,
          child: ListView(
            children: [
              TextFormField(
                controller: namaController,
                decoration: const InputDecoration(labelText: "Nama Barang"),
                validator: (v) => v!.isEmpty ? "Wajib diisi" : null,
              ),
              const SizedBox(height: 12),

              TextFormField(
                controller: jumlahController,
                decoration: const InputDecoration(labelText: "Jumlah"),
                keyboardType: TextInputType.number,
                validator: (v) => v!.isEmpty ? "Wajib diisi" : null,
              ),
              const SizedBox(height: 12),

              // 🔥 SATUAN
              DropdownButtonFormField<String>(
                initialValue: selectedSatuan,
                decoration: const InputDecoration(labelText: "Satuan"),
                items: satuanList
                    .map((s) =>
                        DropdownMenuItem(value: s, child: Text(s)))
                    .toList(),
                onChanged: (v) => setState(() => selectedSatuan = v!),
              ),
              const SizedBox(height: 12),

              TextFormField(
                controller: kategoriController,
                decoration: const InputDecoration(labelText: "Kategori"),
                validator: (v) => v!.isEmpty ? "Wajib diisi" : null,
              ),
              const SizedBox(height: 12),

              TextFormField(
                controller: lokasiController,
                decoration: const InputDecoration(labelText: "Lokasi Gudang"),
                validator: (v) => v!.isEmpty ? "Wajib diisi" : null,
              ),
              const SizedBox(height: 12),

              // 🔥 STEP 4.1 — DROPDOWN POS EVAKUASI
              DropdownButtonFormField<String>(
                initialValue: selectedPostId,
                decoration:
                    const InputDecoration(labelText: "Pos Evakuasi Tujuan"),
                items: evacPosts
                    .map(
                      (post) => DropdownMenuItem(
                        value: post.id,
                        child: Text(post.nama),
                      ),
                    )
                    .toList(),
                onChanged: (v) => setState(() => selectedPostId = v),
                validator: (v) =>
                    v == null ? "Pilih pos tujuan" : null,
              ),
              const SizedBox(height: 12),

              TextFormField(
                controller: tanggalController,
                readOnly: true,
                decoration: const InputDecoration(
                  labelText: "Tanggal Masuk",
                  suffixIcon: Icon(Icons.calendar_today),
                ),
                onTap: () => pilihTanggal(context),
                validator: (v) => v!.isEmpty ? "Wajib diisi" : null,
              ),
              const SizedBox(height: 12),

              TextFormField(
                controller: keteranganController,
                decoration: const InputDecoration(labelText: "Keterangan"),
                maxLines: 2,
              ),
              const SizedBox(height: 20),

              // 🔥 STEP 4.2 — SIMPAN & KIRIM KE POS
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green,
                  minimumSize: const Size(double.infinity, 50),
                ),
                onPressed: () {
                  if (!formKey.currentState!.validate()) return;

                  // simpan ke gudang (opsional, histori)
                  provider.addLogistik(
                    LogistikModel(
                      nama: namaController.text,
                      jumlah:
                          int.tryParse(jumlahController.text) ?? 0,
                      satuan: selectedSatuan,
                      kategori: kategoriController.text,
                      lokasi: lokasiController.text,
                      tanggal: tanggalController.text,
                      keterangan: keteranganController.text,
                    ),
                  );

                  // 🔥 KIRIM KE POS EVAKUASI
                  provider.distributeLogistik(
                    postId: selectedPostId!,
                    namaBarang: namaController.text,
                    jumlah:
                        int.tryParse(jumlahController.text) ?? 0,
                  );

                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text("Logistik berhasil dikirim ke pos"),
                    ),
                  );
                },
                child: const Text(
                  "Simpan & Kirim",
                  style: TextStyle(color: Colors.white),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
