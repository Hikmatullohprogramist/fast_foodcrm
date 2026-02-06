import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../state/reports_controller.dart';

class ReportsPage extends StatefulWidget {
  const ReportsPage({super.key});

  @override
  State<ReportsPage> createState() => _ReportsPageState();
}

class _ReportsPageState extends State<ReportsPage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ReportsController>().load();
    });
  }

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<ReportsController>();
    final dateFormat = DateFormat('dd.MM.yyyy');

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Hisobotlar'),
          bottom: const TabBar(
            tabs: [
              Tab(text: 'Mahsulotlar'),
              Tab(text: 'Sessiyalar'),
            ],
          ),
        ),
        body: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              Row(
                children: [
                  _DateButton(
                    label: 'From: ${dateFormat.format(controller.fromDate)}',
                    onTap: () => _pickDate(context, true),
                  ),
                  const SizedBox(width: 12),
                  _DateButton(
                    label: 'To: ${dateFormat.format(controller.toDate)}',
                    onTap: () => _pickDate(context, false),
                  ),
                  const SizedBox(width: 12),
                  ElevatedButton(
                    onPressed: controller.isBusy ? null : controller.load,
                    child: const Text('Yangilash'),
                  ),
                  const SizedBox(width: 12),
                  OutlinedButton(
                    onPressed: controller.isBusy
                        ? null
                        : () async {
                            final path = await controller.exportExcel();
                            if (!mounted) return;
                            _showExportSnack(context, path);
                          },
                    child: const Text('Excel'),
                  ),
                  const SizedBox(width: 8),
                  OutlinedButton(
                    onPressed: controller.isBusy
                        ? null
                        : () async {
                            final path = await controller.exportPdf();
                            if (!mounted) return;
                            _showExportSnack(context, path);
                          },
                    child: const Text('PDF'),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              if (controller.errorMessage != null)
                Text(
                  controller.errorMessage!,
                  style: const TextStyle(color: Colors.red),
                ),
              const SizedBox(height: 8),
              _SummaryPanel(controller: controller),
              const SizedBox(height: 12),
              Expanded(
                child: TabBarView(
                  children: [
                    _ItemsTable(controller: controller),
                    _SessionsTable(controller: controller),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _pickDate(BuildContext context, bool isFrom) async {
    final controller = context.read<ReportsController>();
    final initial = isFrom ? controller.fromDate : controller.toDate;
    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );
    if (picked == null) return;
    if (isFrom) {
      controller.setRange(picked, controller.toDate);
    } else {
      controller.setRange(controller.fromDate, picked);
    }
  }

  void _showExportSnack(BuildContext context, String? path) {
    if (path == null) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Export: $path')),
    );
  }
}

class _DateButton extends StatelessWidget {
  const _DateButton({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return OutlinedButton(
      onPressed: onTap,
      child: Text(label),
    );
  }
}

class _SummaryPanel extends StatelessWidget {
  const _SummaryPanel({required this.controller});

  final ReportsController controller;

  @override
  Widget build(BuildContext context) {
    final summary = controller.summary;
    if (summary == null) {
      return const Center(child: CircularProgressIndicator());
    }
    return Row(
      children: [
        _SummaryCard(
          title: 'Jami tushum',
          value: NumberFormat.decimalPattern().format(summary.totalRevenue),
        ),
        const SizedBox(width: 12),
        _SummaryCard(
          title: 'Sotilgan mahsulotlar',
          value: summary.totalItems.toString(),
        ),
        const SizedBox(width: 12),
        _SummaryCard(
          title: 'Savdolar soni',
          value: summary.salesCount.toString(),
        ),
      ],
    );
  }
}

class _SummaryCard extends StatelessWidget {
  const _SummaryCard({required this.title, required this.value});

  final String title;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: Theme.of(context).textTheme.bodyLarge),
              const SizedBox(height: 8),
              Text(value, style: Theme.of(context).textTheme.displaySmall),
            ],
          ),
        ),
      ),
    );
  }
}

class _ItemsTable extends StatelessWidget {
  const _ItemsTable({required this.controller});

  final ReportsController controller;

  @override
  Widget build(BuildContext context) {
    if (controller.items.isEmpty) {
      return const Center(child: Text('Ma\'lumot topilmadi.'));
    }

    return SingleChildScrollView(
      child: DataTable(
        columns: const [
          DataColumn(label: Text('Mahsulot')),
          DataColumn(label: Text('Miqdor')),
          DataColumn(label: Text('Narx')),
          DataColumn(label: Text('Jami')),
        ],
        rows: controller.items
            .map(
              (item) => DataRow(
                cells: [
                  DataCell(Text(item.name)),
                  DataCell(Text(item.quantity.toString())),
                  DataCell(Text(item.unitPrice.toString())),
                  DataCell(Text(item.totalAmount.toString())),
                ],
              ),
            )
            .toList(),
      ),
    );
  }
}

class _SessionsTable extends StatelessWidget {
  const _SessionsTable({required this.controller});

  final ReportsController controller;

  @override
  Widget build(BuildContext context) {
    if (controller.sessionItems.isEmpty) {
      return const Center(child: Text('Sessiya topilmadi.'));
    }

    final format = DateFormat('dd.MM.yyyy HH:mm');
    return SingleChildScrollView(
      child: DataTable(
        columns: const [
          DataColumn(label: Text('Sessiya ID')),
          DataColumn(label: Text('Boshlanish')),
          DataColumn(label: Text('Tugash')),
          DataColumn(label: Text('Jami')),
        ],
        rows: controller.sessionItems
            .map(
              (item) => DataRow(
                cells: [
                  DataCell(Text(item.sessionId.toString())),
                  DataCell(
                    Text(format.format(
                        DateTime.fromMillisecondsSinceEpoch(item.startedAt))),
                  ),
                  DataCell(
                    Text(item.endedAt == null
                        ? '-'
                        : format.format(
                            DateTime.fromMillisecondsSinceEpoch(
                                item.endedAt!),
                          )),
                  ),
                  DataCell(Text(
                      NumberFormat.decimalPattern().format(item.totalAmount))),
                ],
              ),
            )
            .toList(),
      ),
    );
  }
}
