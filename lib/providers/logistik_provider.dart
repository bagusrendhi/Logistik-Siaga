import 'dart:async';
import 'package:flutter/material.dart';
import '../models/logistik_model.dart';
import '../models/evacuation_post_model.dart';

// 🔥 STATUS GLOBAL (STEP 5)
enum GlobalDisasterStatus { normal, siaga, darurat }

class LogistikProvider with ChangeNotifier {
  // ===============================
  // 🔹 DATA LOGISTIK (HISTORI GUDANG)
  // ===============================
  final List<LogistikModel> _items = [];

  List<LogistikModel> get items => _items;

  void addLogistik(LogistikModel data) {
    _items.add(data);
    notifyListeners();
  }

  // ===============================
  // 🔹 STATUS DARURAT GLOBAL (STEP 5.1)
  // ===============================
  GlobalDisasterStatus _globalStatus = GlobalDisasterStatus.normal;

  GlobalDisasterStatus get globalStatus => _globalStatus;

  void setGlobalStatus(GlobalDisasterStatus status) {
    _globalStatus = status;
    notifyListeners();
  }

  bool get isEmergency =>
      _globalStatus == GlobalDisasterStatus.darurat;

  // ===============================
  // 🔹 DATA POS EVAKUASI (STEP 2)
  // ===============================
  final List<EvacuationPost> _evacPosts = [
    EvacuationPost(
      id: 'pos1',
      nama: 'Pos Evakuasi',
      lokasi: 'Balai Desa',
      x: 0.45,
      y: 0.40,
      logistik: {
        'Beras': 120,
        'Air Mineral': 80,
        'Selimut': 60,
      },
    ),
    EvacuationPost(
      id: 'pos2',
      nama: 'Balai Desa',
      lokasi: 'Balai Desa Utama',
      x: 0.50,
      y: 0.55,
      logistik: {
        'Mie Instan': 40,
        'Obat-obatan': 30,
      },
    ),
    EvacuationPost(
      id: 'pos3',
      nama: 'Rumah Sakit',
      lokasi: 'RS Umum Desa',
      x: 0.60,
      y: 0.48,
      logistik: {
        'Ambulans': 2,
        'Tenaga Medis': 10,
      },
    ),
  ];

  List<EvacuationPost> get evacPosts => _evacPosts;

  // ===============================
  // 🔥 STEP 4.3 — DISTRIBUSI LOGISTIK KE POS
  // ===============================
  void distributeLogistik({
    required String postId,
    required String namaBarang,
    required int jumlah,
  }) {
    final post = _evacPosts.firstWhere(
      (p) => p.id == postId,
      orElse: () => throw Exception("Pos tidak ditemukan"),
    );

    post.logistik[namaBarang] =
        (post.logistik[namaBarang] ?? 0) + jumlah;

    notifyListeners();
  }

  // ===============================
  // 🔥 STEP 5.2 — WARNA STATUS POS
  // ===============================
  Color getPostStatusColor() {
    switch (_globalStatus) {
      case GlobalDisasterStatus.normal:
        return Colors.green;
      case GlobalDisasterStatus.siaga:
        return Colors.orange;
      case GlobalDisasterStatus.darurat:
        return Colors.red;
    }
  }

  // ===================================================
  // 🔥🔥 STEP C — SIMULASI BENCANA (BARU)
  // ===================================================

  bool _isSimulating = false;
  Timer? _simulationTimer;

  bool get isSimulating => _isSimulating;

  // 🔹 TOGGLE SIMULASI
  void toggleSimulation() {
    _isSimulating = !_isSimulating;

    if (_isSimulating) {
      _startSimulation();
    } else {
      _stopSimulation();
    }

    notifyListeners();
  }

  // 🔹 TIMER SIMULASI (LOGISTIK BERKURANG OTOMATIS)
  void _startSimulation() {
    _simulationTimer?.cancel();

    _simulationTimer = Timer.periodic(
      const Duration(seconds: 3),
      (_) => _consumeLogistik(),
    );
  }

  void _stopSimulation() {
    _simulationTimer?.cancel();
    _simulationTimer = null;
  }

  // 🔹 KURANGI LOGISTIK + UPDATE STATUS
  void _consumeLogistik() {
    for (var post in _evacPosts) {
      post.logistik.updateAll((key, value) {
        if (value <= 0) return 0;
        return value - 1;
      });
    }

    _recalculateGlobalStatus();
    notifyListeners();
  }

  // 🔹 HITUNG STATUS DESA OTOMATIS
  void _recalculateGlobalStatus() {
    final total = _evacPosts.fold<int>(
      0,
      (sum, p) => sum + p.logistik.values.fold(0, (a, b) => a + b),
    );

    if (total < 100) {
      _globalStatus = GlobalDisasterStatus.darurat;
    } else if (total < 250) {
      _globalStatus = GlobalDisasterStatus.siaga;
    } else {
      _globalStatus = GlobalDisasterStatus.normal;
    }
  }

  @override
  void dispose() {
    _simulationTimer?.cancel();
    super.dispose();
  }
}
