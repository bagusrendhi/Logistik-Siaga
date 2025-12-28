import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/logistik_provider.dart';
import '../models/evacuation_post_model.dart';

// 🔹 STATUS POS
enum EvacStatus { aman, siaga, darurat }

class EvacMapScreen extends StatefulWidget {
  const EvacMapScreen({super.key});

  @override
  State<EvacMapScreen> createState() => _EvacMapScreenState();
}

class _EvacMapScreenState extends State<EvacMapScreen> {
  bool showRoute = true;

  
  // 🔹 WARNA STATUS
  
  Color statusColor(EvacStatus status) {
    switch (status) {
      case EvacStatus.aman:
        return Colors.green;
      case EvacStatus.siaga:
        return Colors.orange;
      case EvacStatus.darurat:
        return Colors.red;
    }
  }

  
  // 🔹 STATUS POS BERDASARKAN LOGISTIK
  
  EvacStatus calculatePostStatus(Map<String, int> logistik) {
    final total = logistik.values.fold<int>(0, (a, b) => a + b);
    if (total < 50) return EvacStatus.darurat;
    if (total < 120) return EvacStatus.siaga;
    return EvacStatus.aman;
  }

  
  // 🔹 DIALOG INFO POS
  
  void _showEvacInfo(BuildContext context, EvacuationPost post) {
    final postStatus = calculatePostStatus(post.logistik);

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(post.nama),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text("📍 Lokasi: ${post.lokasi}"),
              const SizedBox(height: 6),
              Text(
                "🚦 Status Pos: ${postStatus.name.toUpperCase()}",
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: statusColor(postStatus),
                ),
              ),
              const Divider(height: 20),
              const Text(
                "📦 Logistik Tersedia",
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 6),
              ...post.logistik.entries.map(
                (e) => Text("• ${e.key}: ${e.value}"),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: Navigator.of(context).pop,
            child: const Text("Tutup"),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<LogistikProvider>(context);
    final evacPosts = provider.evacPosts;

    
    // 🔥 STEP 3 — STATUS GLOBAL DARI PROVIDER
    
    final globalStatus = provider.globalStatus;

    EvacStatus globalEvacStatus;
    switch (globalStatus) {
      case GlobalDisasterStatus.normal:
        globalEvacStatus = EvacStatus.aman;
        break;
      case GlobalDisasterStatus.siaga:
        globalEvacStatus = EvacStatus.siaga;
        break;
      case GlobalDisasterStatus.darurat:
        globalEvacStatus = EvacStatus.darurat;
        break;
    }

    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            return Stack(
              children: [
                
                // 🗺️ MAP + ZOOM
                
                InteractiveViewer(
                  minScale: 1,
                  maxScale: 5,
                  child: SizedBox(
                    width: constraints.maxWidth,
                    height: constraints.maxHeight,
                    child: Stack(
                      children: [
                        Positioned.fill(
                          child: Image.asset(
                            'assets/images/evac_map_desa.png',
                            fit: BoxFit.cover,
                          ),
                        ),

                        // ➡️ RUTE EVAKUASI
                        if (showRoute)
                          CustomPaint(
                            size: Size(
                              constraints.maxWidth,
                              constraints.maxHeight,
                            ),
                            painter: _EvacRoutePainter(),
                          ),

                        // 📍 MARKER POS (TERPENGARUH STATUS GLOBAL)
                        for (final post in evacPosts)
                          Positioned(
                            left: constraints.maxWidth * post.x,
                            top: constraints.maxHeight * post.y,
                            child: GestureDetector(
                              onTap: () => _showEvacInfo(context, post),
                              child: _MarkerEvac(
                                icon: Icons.location_on,
                                color: statusColor(globalEvacStatus),
                                label: post.nama,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),

                // 🔙 BACK
                Positioned(
                  top: 12,
                  left: 12,
                  child: CircleAvatar(
                    backgroundColor: Colors.green,
                    child: IconButton(
                      icon: const Icon(Icons.arrow_back, color: Colors.white),
                      onPressed: () => Navigator.pop(context),
                    ),
                  ),
                ),

                // 🎛️ TOGGLE RUTE
                Positioned(
                  top: 12,
                  right: 12,
                  child: ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor:
                          showRoute ? Colors.orange : Colors.grey,
                    ),
                    onPressed: () {
                      setState(() {
                        showRoute = !showRoute;
                      });
                    },
                    icon: Icon(
                      showRoute ? Icons.visibility : Icons.visibility_off,
                    ),
                    label: Text(
                      showRoute ? "Sembunyikan Rute" : "Lihat Rute",
                    ),
                  ),
                ),

                
                // 🚨 BANNER STATUS GLOBAL DESA
                
                Positioned(
                  top: 70,
                  left: 16,
                  right: 16,
                  child: Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: statusColor(globalEvacStatus),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.warning, color: Colors.white),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            "STATUS DESA: ${globalEvacStatus.name.toUpperCase()}",
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                
                // 📘 LEGENDA STATUS
                
                Positioned(
                  bottom: 16,
                  right: 16,
                  child: Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: Colors.black.withAlpha(180),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _Legend(color: Colors.green, text: "Aman"),
                        _Legend(color: Colors.orange, text: "Siaga"),
                        _Legend(color: Colors.red, text: "Darurat"),
                      ],
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}


// 🔹 MARKER POS

class _MarkerEvac extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String label;

  const _MarkerEvac({
    required this.icon,
    required this.color,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Icon(
          icon,
          color: color,
          size: 42,
          shadows: const [Shadow(color: Colors.black, blurRadius: 4)],
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
          decoration: BoxDecoration(
            color: Colors.black.withAlpha(180),
            borderRadius: BorderRadius.circular(4),
          ),
          child: Text(
            label,
            style: const TextStyle(color: Colors.white, fontSize: 10),
          ),
        ),
      ],
    );
  }
}


// ➡️ RUTE EVAKUASI

class _EvacRoutePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.yellow
      ..strokeWidth = 3
      ..style = PaintingStyle.stroke;

    final path = Path()
      ..moveTo(size.width * 0.50, size.height * 0.80)
      ..lineTo(size.width * 0.30, size.height * 0.50);

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}


// 🔹 LEGENDA

class _Legend extends StatelessWidget {
  final Color color;
  final String text;

  const _Legend({required this.color, required this.text});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        children: [
          Icon(Icons.circle, color: color, size: 12),
          const SizedBox(width: 6),
          Text(text, style: const TextStyle(color: Colors.white)),
        ],
      ),
    );
  }
}
