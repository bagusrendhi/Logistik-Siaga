import 'package:flutter/material.dart';

enum EvacStatus { aman, siaga, darurat }

class EvacuationPost {
  final String id;
  final String nama;
  final String lokasi;
  final double x; // posisi relatif (0–1)
  final double y;
  final Map<String, int> logistik;

  EvacuationPost({
    required this.id,
    required this.nama,
    required this.lokasi,
    required this.x,
    required this.y,
    required this.logistik,
  });

  EvacStatus get status {
    int total = logistik.values.fold(0, (a, b) => a + b);

    if (total >= 150) return EvacStatus.aman;
    if (total >= 60) return EvacStatus.siaga;
    return EvacStatus.darurat;
  }

  Color get statusColor {
    switch (status) {
      case EvacStatus.aman:
        return Colors.green;
      case EvacStatus.siaga:
        return Colors.orange;
      case EvacStatus.darurat:
        return Colors.red;
    }
  }
}
