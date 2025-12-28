import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/logistik_provider.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  
  // 🔹 HITUNG LOGISTIK PER KATEGORI
  
  Map<String, int> _logistikPerKategori(BuildContext context) {
    final provider = Provider.of<LogistikProvider>(context, listen: false);
    final items = provider.items;

    final Map<String, int> result = {};
    for (var item in items) {
      result[item.kategori] =
          (result[item.kategori] ?? 0) + item.jumlah;
    }
    return result;
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<LogistikProvider>(context);
    final items = provider.items;
    final evacPosts = provider.evacPosts;
    final kategoriMap = _logistikPerKategori(context);

    final totalLogistik = evacPosts.fold<int>(
      0,
      (sum, p) => sum + p.logistik.values.fold(0, (a, b) => a + b),
    );

    String statusDesa;
    Color statusColor;

    if (totalLogistik < 100) {
      statusDesa = "DARURAT";
      statusColor = Colors.red;
    } else if (totalLogistik < 250) {
      statusDesa = "SIAGA";
      statusColor = Colors.orange;
    } else {
      statusDesa = "AMAN";
      statusColor = Colors.green;
    }

    
    // 🔥 STEP 2 — PERINGATAN OTOMATIS
    
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (statusDesa == "DARURAT") {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            backgroundColor: Colors.red,
            content: Text("🚨 LOGISTIK KRITIS! STATUS DARURAT"),
            duration: Duration(seconds: 2),
          ),
        );
      }
    });

    return Scaffold(
      appBar: AppBar(
        title: const Text("Dashboard Logistik"),
        backgroundColor: Colors.green,
        actions: [
          // 🔥 BADGE STATUS DESA
          Container(
            margin: const EdgeInsets.symmetric(vertical: 10, horizontal: 6),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: statusColor,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              statusDesa,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 12,
              ),
            ),
          ),

          // ===============================
          // ▶️ STEP 1 — TOMBOL SIMULASI
          // ===============================
          IconButton(
            icon: Icon(
              provider.isSimulating
                  ? Icons.stop_circle
                  : Icons.play_circle,
            ),
            tooltip: "Simulasi Bencana",
            onPressed: () {
              provider.toggleSimulation();

              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  backgroundColor:
                      provider.isSimulating ? Colors.red : Colors.green,
                  content: Text(
                    provider.isSimulating
                        ? "🚨 Simulasi Bencana DIMULAI"
                        : "✅ Simulasi Bencana DIHENTIKAN",
                  ),
                ),
              );
            },
          ),

          // 🗺️ EVAC MAP
          IconButton(
            icon: const Icon(Icons.map),
            tooltip: "Evacuation Map",
            onPressed: () {
              Navigator.pushNamed(context, "/evac-map");
            },
          ),
        ],
      ),

      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // 🔥 STATUS DESA
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: statusColor,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                const Icon(Icons.warning, color: Colors.white, size: 32),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    "STATUS DESA: $statusDesa\nTotal Logistik: $totalLogistik",
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 16),

          // 📊 STATISTIK
          Row(
            children: [
              Expanded(
                child: _StatCard(
                  title: "Pos Evakuasi",
                  value: evacPosts.length.toString(),
                  icon: Icons.location_on,
                  color: Colors.blue,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _StatCard(
                  title: "Jenis Logistik",
                  value: items.length.toString(),
                  icon: Icons.inventory,
                  color: Colors.green,
                ),
              ),
            ],
          ),

          const SizedBox(height: 24),

          const Text(
            "📊 Kondisi Logistik Desa",
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),

          _LogistikChart(
            title: "Total Logistik",
            value: totalLogistik,
            max: 300,
          ),

          const SizedBox(height: 24),

          const Text(
            "📦 Logistik per Kategori",
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),

          kategoriMap.isEmpty
              ? const Text("Belum ada data kategori")
              : Column(
                  children: kategoriMap.entries.map((e) {
                    final percent =
                        (e.value / 200).clamp(0.0, 1.0);
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            "${e.key} (${e.value})",
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 6),
                          LinearProgressIndicator(
                            value: percent,
                            minHeight: 12,
                            backgroundColor: Colors.grey.shade300,
                            valueColor: const AlwaysStoppedAnimation(
                              Colors.green,
                            ),
                          ),
                        ],
                      ),
                    );
                  }).toList(),
                ),

          const SizedBox(height: 24),

          const Text(
            "📦 Data Logistik",
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),

          items.isEmpty
              ? const Text("Belum ada data logistik")
              : Column(
                  children: items.map((data) {
                    return Card(
                      child: ListTile(
                        title: Text(data.nama),
                        subtitle: Text(
                          "${data.jumlah} ${data.satuan} • ${data.kategori}",
                        ),
                      ),
                    );
                  }).toList(),
                ),
        ],
      ),

      floatingActionButton: FloatingActionButton(
        backgroundColor: Colors.green,
        onPressed: () {
          Navigator.pushNamed(context, "/form");
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}


// 🔹 STAT CARD

class _StatCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;
  final Color color;

  const _StatCard({
    required this.title,
    required this.value,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withAlpha(30),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 32),
          const SizedBox(height: 8),
          Text(
            value,
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          const SizedBox(height: 4),
          Text(title, style: const TextStyle(fontSize: 13)),
        ],
      ),
    );
  }
}


// 📊 GRAFIK TOTAL LOGISTIK

class _LogistikChart extends StatefulWidget {
  final String title;
  final int value;
  final int max;

  const _LogistikChart({
    required this.title,
    required this.value,
    required this.max,
  });

  @override
  State<_LogistikChart> createState() => _LogistikChartState();
}

class _LogistikChartState extends State<_LogistikChart>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();

    final targetPercent =
        (widget.value / widget.max).clamp(0.0, 1.0);

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );

    _animation = Tween<double>(
      begin: 0,
      end: targetPercent,
    ).animate(
      CurvedAnimation(
        parent: _controller,
        curve: Curves.easeOutCubic,
      ),
    );

    _controller.forward();
  }

  @override
  void didUpdateWidget(covariant _LogistikChart oldWidget) {
    super.didUpdateWidget(oldWidget);

    final newTarget =
        (widget.value / widget.max).clamp(0.0, 1.0);

    _animation = Tween<double>(
      begin: _animation.value,
      end: newTarget,
    ).animate(
      CurvedAnimation(
        parent: _controller,
        curve: Curves.easeOutCubic,
      ),
    );

    _controller
      ..reset()
      ..forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Color _autoColor(double percent) {
    if (percent >= 0.7) return Colors.green;
    if (percent >= 0.4) return Colors.orange;
    return Colors.red;
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _animation,
      builder: (context, _) {
        final percent = _animation.value;
        final color = _autoColor(percent);

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    "${widget.title} (${widget.value})",
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                Text(
                  "${(percent * 100).toStringAsFixed(0)}%",
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: color,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: LinearProgressIndicator(
                value: percent,
                minHeight: 18,
                backgroundColor: Colors.grey.shade300,
                valueColor: AlwaysStoppedAnimation(color),
              ),
            ),
          ],
        );
      },
    );
  }
} 