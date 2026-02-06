import 'package:fast_foodcrm/features/auth/state/auth_controller.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/utils/color_utils.dart';
import '../../../core/ui/touch_input_field.dart';
import '../../../core/ui/touch_keyboard.dart';
import '../model/category.dart' as pos;
import '../model/product.dart';
import '../state/catalog_controller.dart';
import '../../settings/ui/receipt_settings_tab.dart';
import '../../settings/ui/telegram_settings_tab.dart';
import '../../users/ui/users_management_tab.dart';
import '../../settings/ui/backup_restore_tab.dart';

class ManagementPage extends StatefulWidget {
  const ManagementPage({super.key});

  @override
  State<ManagementPage> createState() => _ManagementPageState();
}

class _ManagementPageState extends State<ManagementPage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<CatalogController>().load();
    });
  }

  @override
  Widget build(BuildContext context) {
    final catalog = context.watch<CatalogController>();
    return DefaultTabController(
      length: 6,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Boshqaruv'),
          bottom: const TabBar(
            tabs: [
              Tab(text: 'Kategoriyalar'),
              Tab(text: 'Mahsulotlar'),
              Tab(text: 'Chek'),
              Tab(text: 'Telegram'),
              Tab(text: 'Userlar'),
              Tab(text: 'Backup'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            _CategoryTab(catalog: catalog),
            _ProductTab(catalog: catalog),
            const ReceiptSettingsTab(),
            const TelegramSettingsTab(),
            const UsersManagementTab(),
            const BackupRestoreTab(),
          ],
        ),
      ),
    );
  }
}

class _CategoryTab extends StatelessWidget {
  const _CategoryTab({required this.catalog});

  final CatalogController catalog;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Kategoriyalar ro‘yxati',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
              ),
              ElevatedButton.icon(
                onPressed: () => _showCategoryDialog(context),
                icon: const Icon(Icons.add),
                label: const Text('Kategoriya qo‘shish'),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Expanded(
            child: ListView.separated(
              itemCount: catalog.categories.length,
              separatorBuilder: (_, __) => const Divider(),
              itemBuilder: (context, index) {
                final category = catalog.categories[index];
                return ListTile(
                  leading: CircleAvatar(
                    backgroundColor: colorFromHex(category.colorHex),
                  ),
                  title: Text(category.name),
                  trailing: IconButton(
                    icon: const Icon(Icons.edit),
                    onPressed: () =>
                        _showCategoryDialog(context, category: category),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _showCategoryDialog(
    BuildContext context, {
    pos.Category? category,
  }) async {
    final controller = TextEditingController(text: category?.name ?? '');
    final colors = _presetColors();
    String selectedColor = category?.colorHex ?? colors.first;

    await showDialog<void>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text(
            category == null
                ? 'Kategoriya qo‘shish'
                : 'Kategoriyani tahrirlash',
          ),
          content: SizedBox(
            width: 420,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TouchInputField(
                  controller: controller,
                  keyboardType: TouchKeyboardType.alpha,
                  labelText: 'Nomi',
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  children: colors
                      .map(
                        (color) => GestureDetector(
                          onTap: () {
                            selectedColor = color;
                            (context as Element).markNeedsBuild();
                          },
                          child: CircleAvatar(
                            backgroundColor: colorFromHex(color),
                            child: selectedColor == color
                                ? const Icon(Icons.check, color: Colors.white)
                                : null,
                          ),
                        ),
                      )
                      .toList(),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Bekor'),
            ),
            ElevatedButton(
              onPressed: () async {
                final name = controller.text.trim();
                if (name.isEmpty) return;
                if (category == null) {
                  await catalog.addCategory(
                    name: name,
                    colorHex: selectedColor,
                  );
                } else {
                  await catalog.updateCategory(
                    id: category.id,
                    name: name,
                    colorHex: selectedColor,
                  );
                }
                if (!context.mounted) return;
                Navigator.pop(context);
              },
              child: const Text('Saqlash'),
            ),
          ],
        );
      },
    );
  }

  List<String> _presetColors() {
    return ['#F2C14E', '#F27A5E', '#4A90E2', '#9B59B6', '#2ECC71', '#E74C3C'];
  }
}

class _ProductTab extends StatelessWidget {
  const _ProductTab({required this.catalog});

  final CatalogController catalog;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Mahsulotlar ro‘yxati',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
              ),
              ElevatedButton.icon(
                onPressed: () => _showProductDialog(context),
                icon: const Icon(Icons.add),
                label: const Text('Mahsulot qo‘shish'),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Expanded(
            child: ListView.separated(
              itemCount: catalog.products.length,
              separatorBuilder: (_, __) => const Divider(),
              itemBuilder: (context, index) {
                final product = catalog.products[index];
                final category = catalog.categories
                    .where((c) => c.id == product.categoryId)
                    .firstOrNull;
                return ListTile(
                  title: Text(product.name),
                  subtitle: Text(
                    '${product.price} so‘m • ${category?.name ?? '-'}',
                  ),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Switch(
                        value: product.isActive,
                        onChanged: (value) async {
                          await catalog.updateProduct(
                            id: product.id,
                            name: product.name,
                            price: product.price,
                            categoryId: product.categoryId,
                            isActive: value,
                          );
                        },
                      ),
                      IconButton(
                        icon: const Icon(Icons.edit),
                        onPressed: () =>
                            _showProductDialog(context, product: product),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _showProductDialog(
    BuildContext context, {
    Product? product,
  }) async {
    final nameController = TextEditingController(text: product?.name ?? '');
    final priceController = TextEditingController(
      text: product == null ? '' : product.price.toString(),
    );
    final categories = catalog.categories;
    int? selectedCategoryId =
        product?.categoryId ??
        (categories.isEmpty ? null : categories.first.id);
    bool isActive = product?.isActive ?? true;

    await showDialog<void>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text(
            product == null ? 'Mahsulot qo‘shish' : 'Mahsulotni tahrirlash',
          ),
          content: SizedBox(
            width: 480,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TouchInputField(
                  controller: nameController,
                  keyboardType: TouchKeyboardType.alpha,
                  labelText: 'Nomi',
                ),
                const SizedBox(height: 12),
                TouchInputField(
                  controller: priceController,
                  keyboardType: TouchKeyboardType.numeric,
                  labelText: 'Narxi (so‘m)',
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<int>(
                  value: selectedCategoryId,
                  items: categories
                      .map(
                        (category) => DropdownMenuItem(
                          value: category.id,
                          child: Text(category.name),
                        ),
                      )
                      .toList(),
                  onChanged: (value) {
                    selectedCategoryId = value;
                  },
                  decoration: const InputDecoration(labelText: 'Kategoriya'),
                ),
                const SizedBox(height: 12),
                SwitchListTile(
                  value: isActive,
                  onChanged: (value) {
                    isActive = value;
                    (context as Element).markNeedsBuild();
                  },
                  title: const Text('Active'),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Bekor'),
            ),
            ElevatedButton(
              onPressed: () async {
                final name = nameController.text.trim();
                final price = int.tryParse(priceController.text.trim()) ?? 0;
                if (name.isEmpty || price <= 0 || selectedCategoryId == null) {
                  return;
                }
                if (product == null) {
                  await catalog.addProduct(
                    name: name,
                    price: price,
                    categoryId: selectedCategoryId!,
                    isActive: isActive,
                  );
                } else {
                  await catalog.updateProduct(
                    id: product.id,
                    name: name,
                    price: price,
                    categoryId: selectedCategoryId!,
                    isActive: isActive,
                  );
                }
                if (!context.mounted) return;
                Navigator.pop(context);
              },
              child: const Text('Saqlash'),
            ),
          ],
        );
      },
    );
  }
}

extension _FirstOrNull<T> on Iterable<T> {
  T? get firstOrNull => isEmpty ? null : first;
}

class AdminPinDialog extends StatefulWidget {
  const AdminPinDialog({super.key});

  @override
  State<AdminPinDialog> createState() => _AdminPinDialogState();
}

class _AdminPinDialogState extends State<AdminPinDialog> {
  final List<int> _digits = [];
  String? _error;
  bool _busy = false;

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Admin PIN'),
      content: SizedBox(
        width: 360,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _PinDots(count: _digits.length),
            const SizedBox(height: 12),
            if (_error != null)
              Text(_error!, style: const TextStyle(color: Colors.red)),
            const SizedBox(height: 12),
            _PinPad(
              onDigit: _handleDigit,
              onBackspace: _handleBackspace,
              onClear: _handleClear,
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: _busy ? null : () => Navigator.pop(context, false),
          child: const Text('Bekor'),
        ),
        ElevatedButton(
          onPressed: _busy ? null : _handleSubmit,
          child: Text(_busy ? 'Tekshirilmoqda...' : 'Tasdiqlash'),
        ),
      ],
    );
  }

  void _handleDigit(int value) {
    if (_digits.length >= 4) return;
    setState(() {
      _digits.add(value);
      _error = null;
    });
  }

  void _handleBackspace() {
    if (_digits.isEmpty) return;
    setState(() {
      _digits.removeLast();
    });
  }

  void _handleClear() {
    setState(() {
      _digits.clear();
    });
  }

  Future<void> _handleSubmit() async {
    if (_digits.length != 4) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    final pin = _digits.join();
    final auth = context.read<AuthController>();
    final ok = await auth.verifyAdminPin(pin);
    if (!mounted) return;
    if (!ok) {
      setState(() {
        _busy = false;
        _error = 'PIN noto‘g‘ri.';
        _digits.clear();
      });
      return;
    }
    Navigator.pop(context, true);
  }
}

class _PinDots extends StatelessWidget {
  const _PinDots({required this.count});

  final int count;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(4, (index) {
        final filled = index < count;
        return Container(
          margin: const EdgeInsets.symmetric(horizontal: 6),
          width: 16,
          height: 16,
          decoration: BoxDecoration(
            color: filled ? Colors.black87 : Colors.transparent,
            border: Border.all(color: Colors.black54, width: 2),
            shape: BoxShape.circle,
          ),
        );
      }),
    );
  }
}

class _PinPad extends StatelessWidget {
  const _PinPad({
    required this.onDigit,
    required this.onBackspace,
    required this.onClear,
  });

  final ValueChanged<int> onDigit;
  final VoidCallback onBackspace;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    final labels = ['1', '2', '3', '4', '5', '6', '7', '8', '9', 'C', '0', '<'];
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        mainAxisSpacing: 8,
        crossAxisSpacing: 8,
        childAspectRatio: 1.4,
      ),
      itemCount: labels.length,
      itemBuilder: (context, index) {
        final label = labels[index];
        return ElevatedButton(
          onPressed: () {
            if (label == 'C') {
              onClear();
            } else if (label == '<') {
              onBackspace();
            } else {
              onDigit(int.parse(label));
            }
          },
          child: Text(label, style: const TextStyle(fontSize: 20)),
        );
      },
    );
  }
}
