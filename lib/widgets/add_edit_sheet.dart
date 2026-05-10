import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import 'package:provider/provider.dart';
import '../models/item_model.dart';
import '../providers/item_provider.dart';

import '../theme/app_theme.dart';
import '../utils/helpers.dart';
import 'category_dropdown.dart';

/// Bottom sheet for adding or editing an item.
class AddEditSheet extends StatefulWidget {
  final ItemModel? item; // null = add mode

  const AddEditSheet({super.key, this.item});

  static Future<void> show(BuildContext context, {ItemModel? item}) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => AddEditSheet(item: item),
    );
  }

  @override
  State<AddEditSheet> createState() => _AddEditSheetState();
}

class _AddEditSheetState extends State<AddEditSheet> {
  final _nameC = TextEditingController();
  final _barcodeC = TextEditingController();
  DateTime? _expiryDate;
  String? _category;
  String? _photoPath;
  bool _isSaving = false;

  bool get isEdit => widget.item != null;

  @override
  void initState() {
    super.initState();
    if (isEdit) {
      _nameC.text = widget.item!.name;
      _barcodeC.text = widget.item!.barcode ?? '';
      _expiryDate = widget.item!.expiryDate;
      _category = widget.item!.category;
      _photoPath = widget.item!.photoPath;
    }
  }

  @override
  void dispose() {
    _nameC.dispose();
    _barcodeC.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _expiryDate ?? now,
      firstDate: DateTime(2020),
      lastDate: DateTime(2050),
    );
    if (picked != null) setState(() => _expiryDate = picked);
  }

  Future<void> _pickImage() async {
    showModalBottomSheet(
      context: context,
      builder: (ctx) => SafeArea(
        child: Wrap(children: [
          ListTile(
            leading: const Icon(Icons.camera_alt_outlined),
            title: const Text('Kamera'),
            onTap: () {
              Navigator.pop(ctx);
              _getImage(ImageSource.camera);
            },
          ),
          ListTile(
            leading: const Icon(Icons.photo_library_outlined),
            title: const Text('Galeri'),
            onTap: () {
              Navigator.pop(ctx);
              _getImage(ImageSource.gallery);
            },
          ),
        ]),
      ),
    );
  }

  Future<void> _getImage(ImageSource source) async {
    final picker = ImagePicker();
    final file = await picker.pickImage(source: source, maxWidth: 800, imageQuality: 80);
    if (file != null) setState(() => _photoPath = file.path);
  }

  Future<void> _save() async {
    if (_nameC.text.trim().isEmpty || _expiryDate == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Nama barang dan tanggal expired wajib diisi')),
      );
      return;
    }

    setState(() => _isSaving = true);
    final provider = context.read<ItemProvider>();
    final returDate = DateHelper.calcReturDate(_expiryDate!);

    final item = ItemModel(
      name: _nameC.text.trim(),
      barcode: _barcodeC.text.trim(),
      category: _category,
      expiryDate: _expiryDate!,
      returnDate: returDate,
      photoPath: _photoPath,
      status: isEdit ? widget.item!.status : ItemStatus.safe,
      createdAt: isEdit ? widget.item!.createdAt : DateTime.now(),
    );

    if (isEdit) {
      await provider.updateItem(widget.item!.id!, item);
    } else {
      await provider.addItem(item);
    }

    if (mounted) {
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Data berhasil disimpan')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;
    return Padding(
      padding: EdgeInsets.fromLTRB(20, 8, 20, 20 + bottomInset),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Title
            Text(
              isEdit ? 'Edit Barang' : 'Tambah Barang',
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 20),

            // Photo
            GestureDetector(
              onTap: _pickImage,
              child: Container(
                height: 120,
                decoration: BoxDecoration(
                  color: AppTheme.surfaceVariant,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppTheme.divider),
                ),
                child: _photoPath != null && _photoPath!.isNotEmpty
                    ? ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: Image.file(File(_photoPath!), fit: BoxFit.cover, width: double.infinity),
                      )
                    : const Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.add_a_photo_outlined, size: 32, color: AppTheme.textHint),
                          SizedBox(height: 6),
                          Text('Tambah Foto', style: TextStyle(color: AppTheme.textHint, fontSize: 13)),
                        ],
                      ),
              ),
            ),
            const SizedBox(height: 16),

            // Name
            TextField(
              controller: _nameC,
              decoration: const InputDecoration(
                labelText: 'Nama Barang',
                prefixIcon: Icon(Icons.inventory_2_outlined, size: 20),
              ),
              textCapitalization: TextCapitalization.words,
            ),
            const SizedBox(height: 12),

            // Barcode (optional)
            TextField(
              controller: _barcodeC,
              decoration: const InputDecoration(
                labelText: 'Barcode (opsional)',
                prefixIcon: Icon(Icons.qr_code, size: 20),
              ),
            ),
            const SizedBox(height: 12),

            // Category
            CategoryDropdown(
              value: _category,
              onChanged: (v) => setState(() => _category = v),
            ),
            const SizedBox(height: 12),

            // Expiry Date
            InkWell(
              onTap: _pickDate,
              borderRadius: BorderRadius.circular(12),
              child: InputDecorator(
                decoration: const InputDecoration(
                  labelText: 'Tanggal Expired',
                  prefixIcon: Icon(Icons.event_outlined, size: 20),
                ),
                child: Text(
                  _expiryDate != null
                      ? DateHelper.formatDisplay(_expiryDate!)
                      : 'Pilih tanggal',
                  style: TextStyle(
                    color: _expiryDate != null ? AppTheme.textPrimary : AppTheme.textHint,
                  ),
                ),
              ),
            ),

            if (_expiryDate != null) ...[
              const SizedBox(height: 8),
              Text(
                'Tanggal Retur: ${DateHelper.formatDisplay(DateHelper.calcReturDate(_expiryDate!))}',
                style: const TextStyle(fontSize: 12, color: AppTheme.textHint),
              ),
            ],
            const SizedBox(height: 24),

            // Save button
            ElevatedButton(
              onPressed: _isSaving ? null : _save,
              child: _isSaving
                  ? const SizedBox(
                      width: 20, height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                  : Text(isEdit ? 'Perbarui' : 'Simpan'),
            ),
          ],
        ),
      ),
    );
  }
}
