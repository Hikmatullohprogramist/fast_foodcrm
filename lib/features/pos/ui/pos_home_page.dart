import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../auth/state/auth_controller.dart';
import '../../../core/utils/color_utils.dart';
import '../../../core/ui/touch_input_field.dart';
import '../../../core/ui/touch_keyboard.dart';
import '../../../core/printing/receipt_printer.dart';
import '../../../core/printing/receipt_preview.dart';
import 'management_page.dart';
import '../../reports/ui/reports_page.dart';
import '../data/sales_repository.dart';
import '../model/cart_item.dart';
import '../model/product.dart';
import '../model/sale_record.dart';
import '../state/cart_controller.dart';
import '../state/catalog_controller.dart';
import '../../session/state/session_controller.dart';
import '../../settings/state/receipt_settings_controller.dart';
import '../../settings/model/receipt_settings.dart';

class PosHomePage extends StatefulWidget {
  const PosHomePage({super.key});

  @override
  State<PosHomePage> createState() => _PosHomePageState();
}

class _PosHomePageState extends State<PosHomePage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<CatalogController>().load();
      context.read<ReceiptSettingsController>().load();
    });
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthController>();
    final session = context.watch<SessionController>();
    final catalog = context.watch<CatalogController>();
    final cart = context.watch<CartController>();
    final receiptSettings = context.watch<ReceiptSettingsController>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Fast Food POS'),
        actions: [
          IconButton(
            onPressed: () async {
              final auth = context.read<AuthController>();
              final user = auth.currentUser;
              var allowed = user?.isAdmin ?? false;
              if (!allowed) {
                final ok = await showDialog<bool>(
                  context: context,
                  builder: (context) => const AdminPinDialog(),
                );
                allowed = ok == true;
              }
              if (!allowed || !context.mounted) return;
              await Navigator.of(
                context,
              ).push(MaterialPageRoute(builder: (_) => const ManagementPage()));
            },
            icon: const Icon(Icons.settings),
            tooltip: 'Boshqaruv',
          ),
          IconButton(
            onPressed: () async {
              final auth = context.read<AuthController>();
              final user = auth.currentUser;
              var allowed = user?.isAdmin ?? false;
              if (!allowed) {
                final ok = await showDialog<bool>(
                  context: context,
                  builder: (context) => const AdminPinDialog(),
                );
                allowed = ok == true;
              }
              if (!allowed || !context.mounted) return;
              await Navigator.of(
                context,
              ).push(MaterialPageRoute(builder: (_) => const ReportsPage()));
            },
            icon: const Icon(Icons.assessment),
            tooltip: 'Hisobotlar',
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Center(
              child: Text('Foydalanuvchi: ${auth.currentUser?.name ?? '-'}'),
            ),
          ),
          _EndSessionButton(auth: auth, session: session),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Expanded(
              flex: 3,
              child: _CatalogPanel(catalog: catalog, cart: cart),
            ),
            const SizedBox(width: 16),
            Expanded(
              flex: 2,
              child: Column(
                children: [
                  Expanded(
                    child: _Panel(
                      title: 'Savat',
                      child: _CartPanel(cart: cart),
                    ),
                  ),
                  const SizedBox(height: 16),
                  _RefundCancelPanel(session: session),
                  const SizedBox(height: 16),
                  _CheckoutPanel(session: session, cart: cart),
                  const SizedBox(height: 16),
                  _SessionInfoPanel(session: session),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CatalogPanel extends StatelessWidget {
  const _CatalogPanel({required this.catalog, required this.cart});

  final CatalogController catalog;
  final CartController cart;

  @override
  Widget build(BuildContext context) {
    if (catalog.isBusy) {
      return const Center(child: CircularProgressIndicator());
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _CategoryChips(catalog: catalog),
        const SizedBox(height: 12),
        _SearchBar(
          initialValue: catalog.search,
          onChanged: (value) => catalog.setSearch(value),
        ),
        const SizedBox(height: 12),
        Expanded(
          child: GridView.builder(
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 4,
              mainAxisSpacing: 12,
              crossAxisSpacing: 12,
              childAspectRatio: 1.2,
            ),
            itemCount: catalog.products.length,
            itemBuilder: (context, index) {
              final product = catalog.products[index];
              return _ProductTile(
                product: product,
                onTap: () => cart.add(product),
              );
            },
          ),
        ),
      ],
    );
  }
}

class _CategoryChips extends StatelessWidget {
  const _CategoryChips({required this.catalog});

  final CatalogController catalog;

  @override
  Widget build(BuildContext context) {
    final categories = catalog.categories;
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          _CategoryChip(
            label: 'Barchasi',
            isSelected: catalog.selectedCategoryId == null,
            onTap: () => catalog.selectCategory(null),
          ),
          ...categories.map(
            (category) => _CategoryChip(
              label: category.name,
              isSelected: catalog.selectedCategoryId == category.id,
              color: colorFromHex(category.colorHex),
              onTap: () => catalog.selectCategory(category.id),
            ),
          ),
        ],
      ),
    );
  }
}

class _CategoryChip extends StatelessWidget {
  const _CategoryChip({
    required this.label,
    required this.isSelected,
    required this.onTap,
    this.color,
  });

  final String label;
  final bool isSelected;
  final VoidCallback onTap;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final background = color ?? Theme.of(context).colorScheme.secondary;
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: ChoiceChip(
        label: Text(
          label,
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w600,
            color: isSelected ? Colors.white : Colors.black87,
          ),
        ),
        labelPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        selected: isSelected,
        onSelected: (_) => onTap(),
        selectedColor: background,
        backgroundColor: Colors.white,
        shape: StadiumBorder(side: BorderSide(color: background, width: 2)),
      ),
    );
  }
}

class _SearchBar extends StatefulWidget {
  const _SearchBar({required this.initialValue, required this.onChanged});

  final String initialValue;
  final ValueChanged<String> onChanged;

  @override
  State<_SearchBar> createState() => _SearchBarState();
}

class _SearchBarState extends State<_SearchBar> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.initialValue);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return TouchInputField(
      controller: _controller,
      keyboardType: TouchKeyboardType.alpha,
      labelText: 'Qidiruv',
      hintText: 'Mahsulot nomi bo‘yicha qidiruv',
      onChanged: widget.onChanged,
    );
  }
}

class _ProductTile extends StatelessWidget {
  const _ProductTile({required this.product, required this.onTap});

  final Product product;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Card(
        color: Colors.white,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(product.name, style: Theme.of(context).textTheme.titleLarge),
              const Spacer(),
              Text(
                '${NumberFormat.decimalPattern().format(product.price)} so‘m',
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _EndSessionButton extends StatelessWidget {
  const _EndSessionButton({required this.auth, required this.session});

  final AuthController auth;
  final SessionController session;

  @override
  Widget build(BuildContext context) {
    final user = auth.currentUser;
    return TextButton(
      onPressed: user == null
          ? null
          : () async {
              await session.endSession(user);
              if (!context.mounted) return;
              if (!session.hasActiveSession) {
                auth.logout();
              }
            },
      child: const Text('Ishni tugatish'),
    );
  }
}

class _Panel extends StatelessWidget {
  const _Panel({required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 12),
            Expanded(child: child),
          ],
        ),
      ),
    );
  }
}

class _CartPanel extends StatelessWidget {
  const _CartPanel({required this.cart});

  final CartController cart;

  @override
  Widget build(BuildContext context) {
    if (cart.items.isEmpty) {
      return const Center(child: Text('Savat bo‘sh'));
    }
    return ListView.separated(
      itemCount: cart.items.length,
      separatorBuilder: (_, __) => const Divider(),
      itemBuilder: (context, index) {
        final item = cart.items[index];
        return _CartItemRow(item: item, cart: cart);
      },
    );
  }
}

class _CartItemRow extends StatelessWidget {
  const _CartItemRow({required this.item, required this.cart});

  final CartItem item;
  final CartController cart;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(
            item.product.name,
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
          ),
        ),
        Text('${NumberFormat.decimalPattern().format(item.product.price)}'),
        const SizedBox(width: 12),
        IconButton(
          onPressed: () => cart.decrement(item),
          icon: const Icon(Icons.remove_circle_outline),
        ),
        Text('${item.quantity}', style: const TextStyle(fontSize: 18)),
        IconButton(
          onPressed: () => cart.increment(item),
          icon: const Icon(Icons.add_circle_outline),
        ),
        const SizedBox(width: 8),
        Text(
          '${NumberFormat.decimalPattern().format(item.totalAmount)}',
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
      ],
    );
  }
}

class _CheckoutPanel extends StatefulWidget {
  const _CheckoutPanel({required this.session, required this.cart});

  final SessionController session;
  final CartController cart;

  @override
  State<_CheckoutPanel> createState() => _CheckoutPanelState();
}

class _CheckoutPanelState extends State<_CheckoutPanel> {
  bool _isDelivery = false;
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _addressController = TextEditingController();

  @override
  void dispose() {
    _phoneController.dispose();
    _addressController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final session = widget.session;
    final cart = widget.cart;
    final receiptSettings = context.watch<ReceiptSettingsController>();
    final total = NumberFormat.decimalPattern().format(cart.totalAmount);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('Jami', style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 8),
            Text(
              '$total so‘m',
              style: Theme.of(context).textTheme.displaySmall,
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: ChoiceChip(
                    label: const Text('Olib ketish'),
                    selected: !_isDelivery,
                    onSelected: (_) => setState(() => _isDelivery = false),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: ChoiceChip(
                    label: const Text('Delivery'),
                    selected: _isDelivery,
                    onSelected: (_) => setState(() => _isDelivery = true),
                  ),
                ),
              ],
            ),
            if (_isDelivery) ...[
              const SizedBox(height: 12),
              TouchInputField(
                controller: _phoneController,
                keyboardType: TouchKeyboardType.numeric,
                labelText: 'Mijoz telefoni',
              ),
              const SizedBox(height: 8),
              TouchInputField(
                controller: _addressController,
                keyboardType: TouchKeyboardType.alpha,
                labelText: 'Manzil',
              ),
            ],
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: cart.isEmpty
                        ? null
                        : () => showReceiptPreview(
                            context: context,
                            items: cart.items,
                            totalAmount: cart.totalAmount,
                            paymentType: 'cash',
                            deliveryType: _isDelivery ? 'delivery' : 'pickup',
                            settings:
                                receiptSettings.settings ??
                                _fallbackReceiptSettings(),
                            customerPhone: _isDelivery
                                ? _phoneController.text.trim()
                                : null,
                            customerAddress: _isDelivery
                                ? _addressController.text.trim()
                                : null,
                          ),
                    child: const Text('Preview'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton(
                    onPressed: cart.isEmpty
                        ? null
                        : () => _checkout(context, 'cash'),
                    child: const Text('Naqd'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton(
                    onPressed: cart.isEmpty
                        ? null
                        : () => _checkout(context, 'card'),
                    child: const Text('Karta'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton(
                    onPressed: cart.isEmpty
                        ? null
                        : () => _checkout(context, 'mixed'),
                    child: const Text('Aralash'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  ReceiptSettings _fallbackReceiptSettings() {
    return ReceiptSettings(
      businessName: 'FAST FOOD POS',
      phone: '+998 00 000 00 00',
      address: 'Toshkent, Manzil 1',
      footer: 'Rahmat!',
      logoPath: null,
      printerName: 'XP-80C',
    );
  }

  Future<void> _checkout(BuildContext context, String paymentType) async {
    final session = widget.session;
    final cart = widget.cart;
    final sessionId = session.activeSession?['id'] as int?;
    if (sessionId == null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Sessiya aktiv emas.')));
      return;
    }
    if (_isDelivery) {
      final phone = _phoneController.text.trim();
      final address = _addressController.text.trim();
      if (phone.isEmpty || address.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Delivery uchun telefon va manzilni kiriting.'),
          ),
        );
        return;
      }
    }
    final total = NumberFormat.decimalPattern().format(cart.totalAmount);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('To‘lovni tasdiqlash'),
        content: Text(
          'Jami: $total so‘m'
          '${_isDelivery ? '\\nDelivery: ${_phoneController.text} / ${_addressController.text}' : ''}',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Bekor'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Tasdiqlash'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    if (!context.mounted) return;

    final repo = context.read<SalesRepository>();
    await repo.createSale(
      sessionId: sessionId,
      paymentType: paymentType,
      items: cart.items,
      deliveryType: _isDelivery ? 'delivery' : 'pickup',
      customerPhone: _isDelivery ? _phoneController.text.trim() : null,
      customerAddress: _isDelivery ? _addressController.text.trim() : null,
    );

    final settings =
        context.read<ReceiptSettingsController>().settings ??
        _fallbackReceiptSettings();
    final printer = ReceiptPrinter(printerName: settings.printerName);
    try {
      await printer.printReceipt(
        items: cart.items,
        totalAmount: cart.totalAmount,
        paymentType: paymentType,
        deliveryType: _isDelivery ? 'delivery' : 'pickup',
        settings: settings,
        customerPhone: _isDelivery ? _phoneController.text.trim() : null,
        customerAddress: _isDelivery ? _addressController.text.trim() : null,
      );
    } catch (_) {}
    cart.clear();
    _phoneController.clear();
    _addressController.clear();
    setState(() => _isDelivery = false);
    if (!context.mounted) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('Savdo yakunlandi.')));
  }
}

class _SessionInfoPanel extends StatelessWidget {
  const _SessionInfoPanel({required this.session});

  final SessionController session;

  @override
  Widget build(BuildContext context) {
    final info = session.activeSession;
    final startMillis = info?['started_at'] as int?;
    final startedAt = startMillis == null
        ? '-'
        : DateFormat(
            'dd.MM.yyyy HH:mm',
          ).format(DateTime.fromMillisecondsSinceEpoch(startMillis));
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Sessiya', style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 8),
            Text('Boshlanish: $startedAt'),
            const SizedBox(height: 4),
            Text('Sessiya ID: ${info?['id'] ?? '-'}'),
            if (session.errorMessage != null) ...[
              const SizedBox(height: 8),
              Text(
                session.errorMessage!,
                style: const TextStyle(color: Colors.red),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _RefundCancelPanel extends StatelessWidget {
  const _RefundCancelPanel({required this.session});

  final SessionController session;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('Bekor qilish', style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => _cancelLast(context),
                    child: const Text('Oxirgi amalni bekor qilish'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () => _refund(context),
                    child: const Text('Refund'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _cancelLast(BuildContext context) async {
    final sessionId = session.activeSession?['id'] as int?;
    if (sessionId == null) return;
    final repo = context.read<SalesRepository>();
    await repo.cancelLastSale(sessionId: sessionId);
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Oxirgi savdo bekor qilindi.')),
    );
  }

  Future<void> _refund(BuildContext context) async {
    final sessionId = session.activeSession?['id'] as int?;
    if (sessionId == null) return;
    final repo = context.read<SalesRepository>();
    final auth = context.read<AuthController>();
    final user = auth.currentUser;
    if (user == null) return;

    final sales = await repo.fetchRecentSales(sessionId: sessionId, limit: 20);
    if (!context.mounted) return;
    final saleId = await showDialog<int?>(
      context: context,
      builder: (context) => _RefundDialog(sales: sales),
    );
    if (saleId == null) return;
    await repo.refundSale(saleId: saleId, userId: user.id);
    if (!context.mounted) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('Refund amalga oshirildi.')));
  }
}

class _RefundDialog extends StatelessWidget {
  const _RefundDialog({required this.sales});

  final List<SaleRecord> sales;

  @override
  Widget build(BuildContext context) {
    final format = DateFormat('HH:mm');
    return AlertDialog(
      title: const Text('Refund uchun savdoni tanlang'),
      content: SizedBox(
        width: 520,
        child: ListView.separated(
          shrinkWrap: true,
          itemCount: sales.length,
          separatorBuilder: (_, __) => const Divider(),
          itemBuilder: (context, index) {
            final sale = sales[index];
            final time = format.format(
              DateTime.fromMillisecondsSinceEpoch(sale.createdAt),
            );
            return ListTile(
              title: Text('#${sale.id} • $time • ${sale.totalAmount} so‘m'),
              subtitle: Text('${sale.paymentType} • ${sale.status}'),
              onTap: sale.status == 'completed'
                  ? () => Navigator.pop(context, sale.id)
                  : null,
            );
          },
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Bekor'),
        ),
      ],
    );
  }
}
