import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/category_provider.dart';
import '../theme/app_theme.dart';

class CategoryDropdown extends StatelessWidget {
  final String? value;
  final ValueChanged<String?> onChanged;

  const CategoryDropdown({super.key, this.value, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return Consumer<CategoryProvider>(
      builder: (context, provider, _) {
        final categories = provider.categoryNames;
        return DropdownButtonFormField<String>(
          initialValue: (value != null && categories.contains(value)) ? value : null,
          decoration: const InputDecoration(
            labelText: 'Kategori',
            prefixIcon: Icon(Icons.label_outline, size: 20),
          ),
          items: [
            ...categories.map((cat) => DropdownMenuItem(value: cat, child: Text(cat))),
            const DropdownMenuItem(
              value: '__add_new__',
              child: Row(children: [
                Icon(Icons.add_circle_outline, size: 18, color: AppTheme.primaryBlue),
                SizedBox(width: 8),
                Text('Tambah Kategori Baru',
                    style: TextStyle(color: AppTheme.primaryBlue, fontWeight: FontWeight.w500)),
              ]),
            ),
          ],
          onChanged: (selected) {
            if (selected == '__add_new__') {
              _showAddDialog(context);
            } else {
              onChanged(selected);
            }
          },
          isExpanded: true,
          hint: const Text('Pilih kategori'),
        );
      },
    );
  }

  void _showAddDialog(BuildContext context) {
    final controller = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Tambah Kategori Baru'),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(hintText: 'Nama kategori'),
          autofocus: true,
          textCapitalization: TextCapitalization.words,
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Batal')),
          ElevatedButton(
            onPressed: () async {
              final name = controller.text.trim();
              if (name.isNotEmpty) {
                await context.read<CategoryProvider>().addCategory(name);
                onChanged(name);
                if (ctx.mounted) Navigator.pop(ctx);
              }
            },
            child: const Text('Tambah'),
          ),
        ],
      ),
    );
  }
}
