
import 'package:flutter/material.dart';

void main() {
  runApp(const SiBudidayaApp());
}

class SiBudidayaApp extends StatelessWidget {
  const SiBudidayaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'SiBudidaya',
      theme: ThemeData(
        colorSchemeSeed: Colors.teal,
        useMaterial3: true,
      ),
      home: const HomePage(),
    );
  }
}

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'SiBudidaya',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.teal,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Dashboard Monitoring',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 6),
            const Text('Pantau pemeliharaan ikan konsumsi Anda.'),
            const SizedBox(height: 20),

            Row(
              children: [
                Expanded(
                  child: infoCard(
                    'Total Kolam',
                    '0',
                    Icons.water,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: infoCard(
                    'Total Ikan',
                    '0',
                    Icons.set_meal,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),

            Row(
              children: [
                Expanded(
                  child: infoCard(
                    'Pemberian Pakan',
                    '0',
                    Icons.restaurant,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: infoCard(
                    'Catatan Pertumbuhan',
                    '0',
                    Icons.trending_up,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 24),
            const Text(
              'Menu Utama',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),

            menuItem(Icons.water, 'Data Kolam'),
            menuItem(Icons.set_meal, 'Data Ikan'),
            menuItem(Icons.restaurant, 'Pencatatan Pakan'),
            menuItem(Icons.trending_up, 'Pertumbuhan Ikan'),
            menuItem(Icons.history, 'Riwayat Pemeliharaan'),
          ],
        ),
      ),
    );
  }

  Widget infoCard(String title, String value, IconData icon) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Icon(icon, size: 30, color: Colors.teal),
            const SizedBox(height: 8),
            Text(
              value,
              style: const TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
            Text(
              title,
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget menuItem(IconData icon, String title) {
    return Card(
      child: ListTile(
        leading: Icon(icon, color: Colors.teal),
        title: Text(title),
        trailing: const Icon(Icons.arrow_forward_ios, size: 16),
      ),
    );
  }
}

