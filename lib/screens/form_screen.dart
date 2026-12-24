
import 'package:flutter/material.dart';
import '../database/database_helper.dart';
import '../models/kegiatan_model.dart';

class FormScreen extends StatefulWidget {
  final Kegiatan? kegiatan;

  const FormScreen({
    super.key,
    this.kegiatan,
  });

  @override
  State<FormScreen> createState() => _FormScreenState();
}

class _FormScreenState extends State<FormScreen> {
  final _formKey = GlobalKey<FormState>();

  final _namaController = TextEditingController();
  final _lokasiController = TextEditingController();
  final _penanggungJawabController = TextEditingController();
  final _keteranganController = TextEditingController();

  final List<String> _jenisKegiatan = [
    'Posyandu Balita',
    'Posyandu Lansia',
    'Imunisasi',
    'Pemeriksaan Kesehatan',
    'Penyuluhan Kesehatan',
    'Lainnya',
  ];

  String? _jenisTerpilih;
  DateTime? _tanggalTerpilih;
  TimeOfDay? _waktuTerpilih;
  bool _isLoading = false;

  bool get _isEdit => widget.kegiatan != null;

  @override
  void initState() {
    super.initState();

    if (_isEdit) {
      final data = widget.kegiatan!;

      _namaController.text = data.namaKegiatan;
      _lokasiController.text = data.lokasi;
      _penanggungJawabController.text = data.penanggungJawab;
      _keteranganController.text = data.keterangan ?? '';

      _jenisTerpilih = data.jenisKegiatan;
      _tanggalTerpilih = DateTime.tryParse(data.tanggal);

      final bagianWaktu = data.waktu.split(':');

      if (bagianWaktu.length == 2) {
        _waktuTerpilih = TimeOfDay(
          hour: int.tryParse(bagianWaktu[0]) ?? 0,
          minute: int.tryParse(bagianWaktu[1]) ?? 0,
        );
      }
    }
  }

  @override
  void dispose() {
    _namaController.dispose();
    _lokasiController.dispose();
    _penanggungJawabController.dispose();
    _keteranganController.dispose();
    super.dispose();
  }

  Future<void> _pilihTanggal() async {
    final tanggal = await showDatePicker(
      context: context,
      initialDate: _tanggalTerpilih ?? DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );

    if (tanggal != null) {
      setState(() {
        _tanggalTerpilih = tanggal;
      });
    }
  }

  Future<void> _pilihWaktu() async {
    final waktu = await showTimePicker(
      context: context,
      initialTime: _waktuTerpilih ?? TimeOfDay.now(),
    );

    if (waktu != null) {
      setState(() {
        _waktuTerpilih = waktu;
      });
    }
  }

  String _formatTanggal(DateTime tanggal) {
    final hari = tanggal.day.toString().padLeft(2, '0');
    final bulan = tanggal.month.toString().padLeft(2, '0');

    return '$hari/$bulan/${tanggal.year}';
  }

  String _formatWaktu(TimeOfDay waktu) {
    final jam = waktu.hour.toString().padLeft(2, '0');
    final menit = waktu.minute.toString().padLeft(2, '0');

    return '$jam:$menit';
  }

  Future<void> _simpanKegiatan() async {
    if (!_formKey.currentState!.validate()) return;

    if (_tanggalTerpilih == null || _waktuTerpilih == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Tanggal dan waktu wajib dipilih!'),
        ),
      );
      return;
    }

    setState(() {
      _isLoading = true;
    });

    final kegiatan = Kegiatan(
      id: widget.kegiatan?.id,
      namaKegiatan: _namaController.text.trim(),
      jenisKegiatan: _jenisTerpilih!,
      lokasi: _lokasiController.text.trim(),
      penanggungJawab: _penanggungJawabController.text.trim(),
      tanggal: _tanggalTerpilih!.toIso8601String().split('T')[0],
      waktu: _formatWaktu(_waktuTerpilih!),
      keterangan: _keteranganController.text.trim().isEmpty
          ? null
          : _keteranganController.text.trim(),
    );

    try {
      if (_isEdit) {
        await DatabaseHelper.instance.updateKegiatan(kegiatan);
      } else {
        await DatabaseHelper.instance.tambahKegiatan(kegiatan);
      }

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            _isEdit
                ? 'Kegiatan berhasil diperbarui!'
                : 'Kegiatan berhasil ditambahkan!',
          ),
          backgroundColor: Colors.green,
        ),
      );

      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal menyimpan kegiatan: $e'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  Widget _field({
    required String label,
    required IconData icon,
    required TextEditingController controller,
  }) {
    return TextFormField(
      controller: controller,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon),
        border: const OutlineInputBorder(),
      ),
      validator: (value) {
        if (value == null || value.trim().isEmpty) {
          return '$label wajib diisi';
        }
        return null;
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_isEdit ? 'Edit Kegiatan' : 'Tambah Kegiatan'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              _field(
                label: 'Nama Kegiatan',
                icon: Icons.event,
                controller: _namaController,
              ),

              const SizedBox(height: 16),

              DropdownButtonFormField<String>(
                initialValue: _jenisTerpilih,
                decoration: const InputDecoration(
                  labelText: 'Jenis Kegiatan',
                  prefixIcon: Icon(Icons.category),
                  border: OutlineInputBorder(),
                ),
                items: _jenisKegiatan.map((jenis) {
                  return DropdownMenuItem(
                    value: jenis,
                    child: Text(jenis),
                  );
                }).toList(),
                onChanged: (value) {
                  setState(() {
                    _jenisTerpilih = value;
                  });
                },
                validator: (value) {
                  if (value == null) {
                    return 'Jenis kegiatan wajib dipilih';
                  }
                  return null;
                },
              ),

              const SizedBox(height: 16),

              _field(
                label: 'Lokasi',
                icon: Icons.location_on,
                controller: _lokasiController,
              ),

              const SizedBox(height: 16),

              _field(
                label: 'Penanggung Jawab',
                icon: Icons.person,
                controller: _penanggungJawabController,
              ),

              const SizedBox(height: 16),

              InkWell(
                onTap: _pilihTanggal,
                child: InputDecorator(
                  decoration: const InputDecoration(
                    labelText: 'Tanggal Kegiatan',
                    prefixIcon: Icon(Icons.calendar_today),
                    border: OutlineInputBorder(),
                  ),
                  child: Text(
                    _tanggalTerpilih == null
                        ? 'Pilih tanggal'
                        : _formatTanggal(_tanggalTerpilih!),
                  ),
                ),
              ),

              const SizedBox(height: 16),

              InkWell(
                onTap: _pilihWaktu,
                child: InputDecorator(
                  decoration: const InputDecoration(
                    labelText: 'Waktu Kegiatan',
                    prefixIcon: Icon(Icons.access_time),
                    border: OutlineInputBorder(),
                  ),
                  child: Text(
                    _waktuTerpilih == null
                        ? 'Pilih waktu'
                        : _formatWaktu(_waktuTerpilih!),
                  ),
                ),
              ),

              const SizedBox(height: 16),

              TextFormField(
                controller: _keteranganController,
                maxLines: 3,
                decoration: const InputDecoration(
                  labelText: 'Keterangan (Opsional)',
                  prefixIcon: Icon(Icons.notes),
                  border: OutlineInputBorder(),
                ),
              ),

              const SizedBox(height: 25),

              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton.icon(
                  onPressed: _isLoading ? null : _simpanKegiatan,
                  icon: _isLoading
                      ? const SizedBox(
                          height: 18,
                          width: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Icon(Icons.save),
                  label: Text(
                    _isLoading ? 'Menyimpan...' : 'Simpan Kegiatan',
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
