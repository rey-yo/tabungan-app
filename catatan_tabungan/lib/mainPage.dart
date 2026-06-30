import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:app_tabungan/api_helper.dart';

class MainPage extends StatefulWidget {
  final String username;
  final int userId;
  const MainPage({super.key, required this.username, required this.userId});

  @override
  State<MainPage> createState() => _MainPageState();
}

class _MainPageState extends State<MainPage> {
  final ApiHelper _api = ApiHelper();
  List<dynamic> _tabunganList = [];
  int _totalPemasukan = 0;
  int _totalBelanja = 0;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);
    try {
      final data = await _api.getTabunganByUser(widget.userId);
      setState(() {
        _tabunganList = data;
        _hitungTotal();
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
      _showSnackbar('Error load data: $e', Colors.redAccent);
    }
  }

  // ============================================================
  // FIX: PAKAI int BUKAN double!
  // ============================================================
  void _hitungTotal() {
    _totalPemasukan = 0;
    _totalBelanja = 0;
    for (var item in _tabunganList) {
      String raw = item['nominal'].toString();
      String clean = raw.replaceAll('.', '').replaceAll(',', '');
      int nominal = int.tryParse(clean) ?? 0;
      
      if (item['kategori'].toString().toLowerCase() == 'pemasukan') {
        _totalPemasukan += nominal;
      } else {
        _totalBelanja += nominal;
      }
    }
  }

  // ============================================================
  // FIX: FORMAT RUPIAH DARI int
  // ============================================================
  String _formatRupiah(int value) {
    return NumberFormat.currency(
      locale: 'id',
      symbol: 'Rp ',
      decimalDigits: 0,
    ).format(value);
  }

  String _cleanNominal(String value) {
    return value.replaceAll('.', '').replaceAll(',', '');
  }

  void _showSnackbar(String message, Color color) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: color),
    );
  }

  void _tampilkanForm({Map<String, dynamic>? data}) {
    final TextEditingController _nominalCtrl = TextEditingController(
      text: data != null ? data['nominal'].toString() : '',
    );
    String _kategoriDipilih = data != null ? data['kategori'].toString() : 'Pemasukan';

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Padding(
              padding: EdgeInsets.only(
                bottom: MediaQuery.of(context).viewInsets.bottom,
                top: 20,
                left: 20,
                right: 20,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 60,
                    height: 5,
                    decoration: BoxDecoration(
                      color: Colors.grey[300],
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    data == null ? 'Tambah Catatan' : 'Edit Catatan',
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Colors.lightBlueAccent,
                    ),
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: _nominalCtrl,
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(
                      labelText: 'Nominal (Rp)',
                      prefixText: 'Rp ',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  DropdownButtonFormField<String>(
                    value: _kategoriDipilih,
                    decoration: InputDecoration(
                      labelText: 'Kategori',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                    items: ['Pemasukan', 'Belanja'].map((value) {
                      return DropdownMenuItem<String>(
                        value: value,
                        child: Text(value),
                      );
                    }).toList(),
                    onChanged: (value) {
                      setModalState(() => _kategoriDipilih = value!);
                    },
                  ),
                  const SizedBox(height: 20),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.lightBlueAccent,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                      onPressed: () async {
                        if (_nominalCtrl.text.isEmpty) {
                          _showSnackbar('Nominal harus diisi!', Colors.orange);
                          return;
                        }
                        
                        String nominalClean = _cleanNominal(_nominalCtrl.text);
                        if (nominalClean.isEmpty || int.tryParse(nominalClean) == null) {
                          _showSnackbar('Nominal tidak valid!', Colors.redAccent);
                          return;
                        }

                        try {
                          if (data == null) {
                            var result = await _api.insertTabungan(
                              nominalClean,
                              _kategoriDipilih,
                              widget.userId,
                            );
                            if (result['status'] == 'sukses') {
                              _showSnackbar('Data berhasil ditambahkan!', Colors.green);
                            } else {
                              _showSnackbar(result['message'] ?? 'Gagal tambah data!', Colors.redAccent);
                            }
                          } else {
                            var result = await _api.updateTabungan(
                              data['id'],
                              nominalClean,
                              _kategoriDipilih,
                            );
                            if (result['status'] == 'sukses') {
                              _showSnackbar('Data berhasil diupdate!', Colors.blue);
                            } else {
                              _showSnackbar(result['message'] ?? 'Gagal update data!', Colors.redAccent);
                            }
                          }
                          Navigator.pop(context);
                          await _loadData();
                        } catch (e) {
                          _showSnackbar('Error: $e', Colors.redAccent);
                        }
                      },
                      child: Text(data == null ? 'Simpan' : 'Update'),
                    ),
                  ),
                  const SizedBox(height: 20),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Future<void> _hapusData(int id) async {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Hapus Data'),
          content: const Text('Yakin ingin menghapus data ini?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Batal'),
            ),
            TextButton(
              onPressed: () async {
                Navigator.pop(context);
                try {
                  var result = await _api.deleteTabungan(id);
                  if (result['status'] == 'sukses') {
                    _showSnackbar('Data berhasil dihapus!', Colors.redAccent);
                    await _loadData();
                  } else {
                    _showSnackbar(result['message'] ?? 'Gagal hapus data!', Colors.redAccent);
                  }
                } catch (e) {
                  _showSnackbar('Error hapus data: $e', Colors.redAccent);
                }
              },
              child: const Text('Hapus', style: TextStyle(color: Colors.red)),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Catatan Tabungan'),
        centerTitle: true,
        backgroundColor: Colors.lightBlueAccent,
        foregroundColor: Colors.white,
        elevation: 0,
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: Row(
              children: [
                const Icon(Icons.person),
                const SizedBox(width: 4),
                Text(widget.username),
              ],
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          Container(
            margin: const EdgeInsets.all(16),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [Colors.lightBlueAccent.shade700, Colors.lightBlueAccent.shade200],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                  color: Colors.lightBlueAccent.withOpacity(0.3),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _buildInfoCard('Pemasukan', _totalPemasukan, Colors.green),
                    _buildInfoCard('Belanja', _totalBelanja, Colors.red),
                  ],
                ),
                const Divider(color: Colors.white, height: 24),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Text(
                      'Saldo: ',
                      style: TextStyle(color: Colors.white, fontSize: 16),
                    ),
                    Text(
                      _formatRupiah(_totalPemasukan - _totalBelanja),
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _tabunganList.isEmpty
                    ? const Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.receipt_long, size: 64, color: Colors.grey),
                            SizedBox(height: 8),
                            Text('Belum ada catatan tabungan!', style: TextStyle(color: Colors.grey)),
                          ],
                        ),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        itemCount: _tabunganList.length,
                        itemBuilder: (context, index) {
                          var item = _tabunganList[index];
                          bool isPemasukan = item['kategori'].toString().toLowerCase() == 'pemasukan';
                          int nominal = int.tryParse(item['nominal'].toString().replaceAll('.', '')) ?? 0;
                          return Card(
                            elevation: 2,
                            margin: const EdgeInsets.only(bottom: 8),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: ListTile(
                              leading: CircleAvatar(
                                backgroundColor: isPemasukan ? Colors.green.shade100 : Colors.red.shade100,
                                child: Icon(
                                  isPemasukan ? Icons.arrow_upward : Icons.arrow_downward,
                                  color: isPemasukan ? Colors.green : Colors.red,
                                ),
                              ),
                              title: Text(
                                _formatRupiah(nominal),
                                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                              ),
                              subtitle: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text('${item['kategori']}'),
                                  Text(
                                    item['tanggal'] ?? '',
                                    style: const TextStyle(fontSize: 12, color: Colors.grey),
                                  ),
                                ],
                              ),
                              trailing: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  IconButton(
                                    icon: const Icon(Icons.edit, color: Colors.lightBlueAccent),
                                    onPressed: () => _tampilkanForm(data: item),
                                  ),
                                  IconButton(
                                    icon: const Icon(Icons.delete, color: Colors.redAccent),
                                    onPressed: () => _hapusData(item['id']),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _tampilkanForm(),
        backgroundColor: Colors.lightBlueAccent,
        foregroundColor: Colors.white,
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _buildInfoCard(String label, int value, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.2),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Text(
            label,
            style: const TextStyle(color: Colors.white, fontSize: 14),
          ),
          Text(
            _formatRupiah(value),
            style: TextStyle(
              color: color,
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}