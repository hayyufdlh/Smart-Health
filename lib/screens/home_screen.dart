
import 'package:flutter/material.dart';
import '../database/database_helper.dart';
import '../models/kegiatan_model.dart';
import '../widgets/bottom_navbar.dart';
import 'list_screen.dart';
import 'form_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _currentIndex = 0;

  Future<List<Kegiatan>> _ambilData() {
    return DatabaseHelper.instance.getSemuaKegiatan();
  }

  Future<void> _bukaForm() async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const FormScreen(),
      ),
    );

    setState(() {});
  }

  void _gantiHalaman(int index) {
    setState(() {
      _currentIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _currentIndex == 0
          ? _halamanBeranda()
          : const ListScreen(),
      floatingActionButton: _currentIndex == 0
          ? FloatingActionButton.extended(
              onPressed: _bukaForm,
              backgroundColor: const Color(0xFF168BEA),
              foregroundColor: Colors.white,
              icon: const Icon(Icons.add),
              label: const Text('Tambah Kegiatan'),
            )
          : null,
      bottomNavigationBar: BottomNavBar(
        currentIndex: _currentIndex,
        onTap: _gantiHalaman,
      ),
    );
  }

  Widget _halamanBeranda() {
    return SafeArea(
      child: RefreshIndicator(
        onRefresh: () async {
          setState(() {});
        },
        child: FutureBuilder<List<Kegiatan>>(
          future: _ambilData(),
          builder: (context, snapshot) {
            final data = snapshot.data ?? [];

            return ListView(
              padding: const EdgeInsets.all(20),
              children: [
                const SizedBox(height: 15),

                const Text(
                  'Selamat Datang di',
                  style: TextStyle(
                    fontSize: 16,
                    color: Colors.grey,
                  ),
                ),

                const Text(
                  'PosyanduKu',
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF168BEA),
                  ),
                ),

                const SizedBox(height: 8),

                const Text(
                  'Kelola jadwal dan kegiatan Posyandu dengan lebih mudah.',
                  style: TextStyle(fontSize: 14),
                ),

                const SizedBox(height: 25),

                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: const Color(0xFF168BEA),
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: Row(
                    children: [
                      const Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Total Kegiatan',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 16,
                              ),
                            ),
                            SizedBox(height: 8),
                            Text(
                              'Kegiatan Posyandu',
                              style: TextStyle(
                                color: Colors.white70,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Text(
                        '${data.length}',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 40,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 25),

                const Text(
                  'Kegiatan Terbaru',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 12),

                if (snapshot.connectionState == ConnectionState.waiting)
                  const Center(child: CircularProgressIndicator())
                else if (data.isEmpty)
                  const Card(
                    child: Padding(
                      padding: EdgeInsets.all(20),
                      child: Text(
                        'Belum ada kegiatan. Yuk, tambahkan kegiatan pertama!',
                        textAlign: TextAlign.center,
                      ),
                    ),
                  )
                else
                  ...data.take(3).map(
                    (kegiatan) => Card(
                      color: Colors.white,
                      child: ListTile(
                        leading: const CircleAvatar(
                          backgroundColor: Color(0xFFE2F2FF),
                          child: Icon(
                            Icons.event,
                            color: Color(0xFF168BEA),
                          ),
                        ),
                        title: Text(kegiatan.namaKegiatan),
                        subtitle: Text(
                          '${kegiatan.tanggal} • ${kegiatan.waktu}',
                        ),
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
