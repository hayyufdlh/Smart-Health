
import 'package:flutter/material.dart';
import '../database/database_helper.dart';
import '../models/kegiatan_model.dart';
import 'form_screen.dart';

class ListScreen extends StatefulWidget {
  const ListScreen({super.key});

  @override
  State<ListScreen> createState() => _ListScreenState();
}

class _ListScreenState extends State<ListScreen> {
  late Future<List<Kegiatan>> _futureKegiatan;

  @override
  void initState() {
    super.initState();
    _refreshData();
  }

  void _refreshData() {
    _futureKegiatan = DatabaseHelper.instance.getSemuaKegiatan();
  }

  Future<void> _bukaForm({Kegiatan? kegiatan}) async {
    final hasil = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => FormScreen(kegiatan: kegiatan),
      ),
    );

    if (hasil == true && mounted) {
      setState(() {
        _refreshData();
      });
    }
  }

  Future<void> _hapusKegiatan(Kegiatan kegiatan) async {
    final konfirmasi = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Hapus Kegiatan'),
          content: Text(
            'Apakah kamu yakin ingin menghapus '
            '"${kegiatan.namaKegiatan}"?',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Batal'),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,
              ),
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Hapus'),
            ),
          ],
        );
      },
    );

    if (konfirmasi == true) {
      try {
        await DatabaseHelper.instance.hapusKegiatan(kegiatan.id!);

        if (!mounted) return;

        setState(() {
          _refreshData();
        });

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Kegiatan berhasil dihapus!'),
            backgroundColor: Colors.green,
          ),
        );
      } catch (e) {
        if (!mounted) return;

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Gagal menghapus kegiatan: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  String _formatTanggal(String tanggal) {
    final date = DateTime.tryParse(tanggal);

    if (date == null) return tanggal;

    final hari = date.day.toString().padLeft(2, '0');
    final bulan = date.month.toString().padLeft(2, '0');

    return '$hari/$bulan/${date.year}';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Daftar Kegiatan'),
      ),
      body: FutureBuilder<List<Kegiatan>>(
        future: _futureKegiatan,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          if (snapshot.hasError) {
            return Center(
              child: Text('Terjadi kesalahan: ${snapshot.error}'),
            );
          }

          final kegiatanList = snapshot.data ?? [];

          if (kegiatanList.isEmpty) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(25),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(
                      Icons.event_busy,
                      size: 75,
                      color: Colors.grey,
                    ),
                    const SizedBox(height: 15),
                    const Text(
                      'Belum Ada Kegiatan',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Tambahkan kegiatan Posyandu untuk mulai mengelola jadwal.',
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 20),
                    ElevatedButton.icon(
                      onPressed: () => _bukaForm(),
                      icon: const Icon(Icons.add),
                      label: const Text('Tambah Kegiatan'),
                    ),
                  ],
                ),
              ),
            );
          }

          return RefreshIndicator(
            onRefresh: () async {
              setState(() {
                _refreshData();
              });
              await _futureKegiatan;
            },
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: kegiatanList.length,
              itemBuilder: (context, index) {
                final kegiatan = kegiatanList[index];

                return Card(
                  color: Colors.white,
                  margin: const EdgeInsets.only(bottom: 14),
                  elevation: 2,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const CircleAvatar(
                              backgroundColor: Color(0xFFE2F2FF),
                              child: Icon(
                                Icons.event,
                                color: Color(0xFF168BEA),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                kegiatan.namaKegiatan,
                                style: const TextStyle(
                                  fontSize: 17,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ],
                        ),

                        const Divider(height: 24),

                        _info(
                          Icons.category,
                          kegiatan.jenisKegiatan,
                        ),
                        _info(
                          Icons.location_on,
                          kegiatan.lokasi,
                        ),
                        _info(
                          Icons.person,
                          kegiatan.penanggungJawab,
                        ),
                        _info(
                          Icons.calendar_today,
                          _formatTanggal(kegiatan.tanggal),
                        ),
                        _info(
                          Icons.access_time,
                          kegiatan.waktu,
                        ),

                        if (kegiatan.keterangan != null &&
                            kegiatan.keterangan!.isNotEmpty)
                          _info(
                            Icons.notes,
                            kegiatan.keterangan!,
                          ),

                        const SizedBox(height: 10),

                        Row(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            TextButton.icon(
                              onPressed: () {
                                _bukaForm(kegiatan: kegiatan);
                              },
                              icon: const Icon(Icons.edit),
                              label: const Text('Edit'),
                            ),
                            TextButton.icon(
                              onPressed: () {
                                _hapusKegiatan(kegiatan);
                              },
                              icon: const Icon(
                                Icons.delete,
                                color: Colors.red,
                              ),
                              label: const Text(
                                'Hapus',
                                style: TextStyle(color: Colors.red),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _bukaForm(),
        backgroundColor: const Color(0xFF168BEA),
        foregroundColor: Colors.white,
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _info(IconData icon, String text) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Icon(
            icon,
            size: 18,
            color: Colors.grey[600],
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(text),
          ),
        ],
      ),
    );
  }
}
