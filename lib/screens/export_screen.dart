import 'dart:io';
import 'package:flutter/material.dart';
import 'package:excel/excel.dart' hide Border;
import 'package:permission_handler/permission_handler.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:provider/provider.dart';
import '../providers/item_provider.dart';
import '../services/database_service.dart';
import '../theme/app_theme.dart';
import '../utils/helpers.dart';

class ExportScreen extends StatefulWidget {
  const ExportScreen({super.key});
  @override
  State<ExportScreen> createState() => _ExportScreenState();
}

class _ExportScreenState extends State<ExportScreen> {
  String _status = '';
  bool _loading = false;
  String? _lastFilePath;

  Future<bool> _requestPermission() async {
    var st = await Permission.storage.status;
    if (!st.isGranted) st = await Permission.storage.request();
    if (await Permission.manageExternalStorage.isDenied) {
      await Permission.manageExternalStorage.request();
    }
    return st.isGranted || await Permission.manageExternalStorage.isGranted;
  }

  Future<void> _export() async {
    setState(() { _loading = true; _status = 'Membuat file...'; });
    try {
      final perm = await _requestPermission();
      if (!perm) {
        setState(() { _loading = false; _status = 'Izin penyimpanan ditolak'; });
        return;
      }

      final items = await DatabaseService().getItems(orderBy: 'expired_date ASC');
      final excel = Excel.createExcel();
      final sheet = excel['Data Expired'];

      sheet.appendRow(['No', 'Barcode', 'Nama Barang', 'Kategori', 'Expired', 'Retur', 'Status']);

      for (var i = 0; i < items.length; i++) {
        final item = items[i];
        sheet.appendRow([
          i + 1,
          item.barcode ?? '',
          item.name,
          item.category ?? '',
          item.expiryDate.toIso8601String().substring(0, 10),
          item.returnDate.toIso8601String().substring(0, 10),
          StatusHelper.statusLabel(item.displayStatus),
        ]);
      }

      final bytes = excel.encode()!;
      Directory? dir;
      try {
        dir = await getDownloadsDirectory();
        dir ??= await getApplicationDocumentsDirectory();
      } catch (_) {
        dir = await getApplicationDocumentsDirectory();
      }

      final ts = DateTime.now().millisecondsSinceEpoch;
      final filePath = '${dir.path}/exreport_data_$ts.xlsx';
      final file = File(filePath);
      await file.writeAsBytes(bytes);

      _lastFilePath = filePath;
      setState(() { _loading = false; _status = 'Berhasil! File disimpan di:\n$filePath'; });
    } catch (e) {
      setState(() { _loading = false; _status = 'Gagal: $e'; });
    }
  }

  void _shareFile() {
    if (_lastFilePath != null) {
      Share.shareXFiles([XFile(_lastFilePath!)], text: 'Laporan ExReport');
    }
  }

  void _shareText() {
    final stats = context.read<ItemProvider>().stats;
    final text = ShareHelper.shareReportIntro(
      stats['total'] ?? 0, stats['safe'] ?? 0,
      stats['warning'] ?? 0, stats['expired'] ?? 0,
    );
    Share.share(text);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Ekspor Data')),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Export card
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: AppTheme.surface,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppTheme.divider),
              ),
              child: Column(children: [
                const Icon(Icons.table_chart_outlined, size: 48, color: AppTheme.primaryBlue),
                const SizedBox(height: 12),
                const Text('Ekspor ke Excel', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
                const SizedBox(height: 6),
                const Text('Semua data barang akan diekspor ke file Excel (.xlsx)',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: AppTheme.textHint, fontSize: 13)),
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity, height: 48,
                  child: ElevatedButton.icon(
                    onPressed: _loading ? null : _export,
                    icon: _loading
                        ? const SizedBox(width: 18, height: 18,
                            child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                        : const Icon(Icons.file_download),
                    label: Text(_loading ? 'Memproses...' : 'Generate Excel'),
                  ),
                ),
              ]),
            ),
            const SizedBox(height: 16),

            if (_status.isNotEmpty)
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: _status.startsWith('Berhasil') ? AppTheme.statusSafeLight : AppTheme.statusWarningLight,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(_status, style: const TextStyle(fontSize: 13)),
              ),

            if (_lastFilePath != null) ...[
              const SizedBox(height: 12),
              OutlinedButton.icon(
                onPressed: _shareFile,
                icon: const Icon(Icons.share),
                label: const Text('Bagikan File Excel'),
              ),
            ],

            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: _shareText,
              icon: const Icon(Icons.chat_outlined),
              label: const Text('Bagikan Ringkasan (WhatsApp)'),
            ),
          ],
        ),
      ),
    );
  }
}
