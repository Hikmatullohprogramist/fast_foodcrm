import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../../core/ui/touch_input_field.dart';
import '../../../core/ui/touch_keyboard.dart';
import '../../../core/telegram/telegram_queue_service.dart';
import '../../../core/telegram/telegram_queue_item.dart';
import '../model/telegram_settings.dart';
import '../state/telegram_settings_controller.dart';

class TelegramSettingsTab extends StatefulWidget {
  const TelegramSettingsTab({super.key});

  @override
  State<TelegramSettingsTab> createState() => _TelegramSettingsTabState();
}

class _TelegramSettingsTabState extends State<TelegramSettingsTab> {
  final _tokenController = TextEditingController();
  final _chatIdController = TextEditingController();
  TelegramSettings? _lastSettings;
  String? _lastStatus;
  String? _lastHint;
  TelegramQueueStats? _stats;
  List<TelegramQueueItem> _items = [];
  bool _loadingQueue = false;

  @override
  void dispose() {
    _tokenController.dispose();
    _chatIdController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<TelegramSettingsController>();
    final settings = controller.settings;

    if (settings == null && !controller.isBusy) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        context.read<TelegramSettingsController>().load();
      });
    }

    if (controller.isBusy && settings == null) {
      return const Center(child: CircularProgressIndicator());
    }

    if (settings != null && settings != _lastSettings) {
      _tokenController.text = settings.botToken;
      _chatIdController.text = settings.chatId;
      _lastSettings = settings;
    }

    if (_stats == null && !_loadingQueue) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _loadQueue(context);
      });
    }

    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Telegram sozlamalari',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: 520,
            child: Row(
              children: [
                Expanded(
                  child: TouchInputField(
                    controller: _tokenController,
                    keyboardType: TouchKeyboardType.alphanumeric,
                    labelText: 'Bot token',
                  ),
                ),
                const SizedBox(width: 8),
                IconButton(
                  tooltip: 'Copy',
                  onPressed: () async {
                    await Clipboard.setData(
                      ClipboardData(text: _tokenController.text.trim()),
                    );
                    if (!context.mounted) return;
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Token clipboardga nusxalandi')),
                    );
                  },
                  icon: const Icon(Icons.copy),
                ),
                IconButton(
                  tooltip: 'Paste',
                  onPressed: () async {
                    final data = await Clipboard.getData('text/plain');
                    final text = data?.text ?? '';
                    if (text.isEmpty) return;
                    _tokenController.text = text.trim();
                    setState(() {});
                  },
                  icon: const Icon(Icons.paste),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: 320,
            child: Row(
              children: [
                Expanded(
                  child: TouchInputField(
                    controller: _chatIdController,
                    keyboardType: TouchKeyboardType.alphanumeric,
                    labelText: 'Chat ID',
                  ),
                ),
                const SizedBox(width: 8),
                IconButton(
                  tooltip: 'Copy',
                  onPressed: () async {
                    await Clipboard.setData(
                      ClipboardData(text: _chatIdController.text.trim()),
                    );
                    if (!context.mounted) return;
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Chat ID clipboardga nusxalandi')),
                    );
                  },
                  icon: const Icon(Icons.copy),
                ),
                IconButton(
                  tooltip: 'Paste',
                  onPressed: () async {
                    final data = await Clipboard.getData('text/plain');
                    final text = data?.text ?? '';
                    if (text.isEmpty) return;
                    _chatIdController.text = text.trim();
                    setState(() {});
                  },
                  icon: const Icon(Icons.paste),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          if (controller.errorMessage != null)
            Text(
              controller.errorMessage!,
              style: const TextStyle(color: Colors.red),
            ),
          if (_lastStatus != null) ...[
            const SizedBox(height: 8),
            Text(
              _lastStatus!,
              style: const TextStyle(color: Colors.red),
            ),
          ],
          if (_lastHint != null) ...[
            const SizedBox(height: 4),
            Text(
              _lastHint!,
              style: const TextStyle(color: Colors.orange),
            ),
          ],
          const SizedBox(height: 8),
          Row(
            children: [
              ElevatedButton(
                onPressed: controller.isBusy
                    ? null
                    : () async {
                        final settings = TelegramSettings(
                          botToken: _tokenController.text.trim(),
                          chatId: _chatIdController.text.trim(),
                        );
                        await controller.save(settings);
                      },
                child: Text(controller.isBusy ? 'Saqlanmoqda...' : 'Saqlash'),
              ),
              const SizedBox(width: 12),
              OutlinedButton(
                onPressed: controller.isBusy
                    ? null
                    : () async {
                        final settings = TelegramSettings(
                          botToken: _tokenController.text.trim(),
                          chatId: _chatIdController.text.trim(),
                        );
                        await controller.save(settings);
                        final queue = context.read<TelegramQueueService>();
                        await queue.enqueueMessage(
                          type: 'test',
                          text: 'Test message: Telegram bot ishlayapti.',
                        );
                        final result = await queue.processQueueOnce();
                        if (!context.mounted) return;
                        setState(() {
                          _lastStatus =
                              'Test: yuborildi=${result.sent}, xato=${result.failed}, '
                              'navbat=${result.pending}'
                              '${result.lastError == null ? '' : '\\n${result.lastError}'}';
                          _lastHint = _buildHint(result.lastError);
                        });
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              'Test: yuborildi=${result.sent}, xato=${result.failed}, '
                              'navbat=${result.pending}${result.lastError == null ? '' : '\\n${result.lastError}'}',
                            ),
                          ),
                        );
                      },
                child: const Text('Test message'),
              ),
              const SizedBox(width: 12),
              OutlinedButton(
                onPressed: controller.isBusy
                    ? null
                    : () async {
                        final queue = context.read<TelegramQueueService>();
                        final result = await queue.processQueueOnce();
                        if (!context.mounted) return;
                        setState(() {
                          _lastStatus =
                              'Queue: ishladi=${result.processed}, yuborildi=${result.sent}, '
                              'xato=${result.failed}, navbat=${result.pending}'
                              '${result.lastError == null ? '' : '\\n${result.lastError}'}';
                          _lastHint = _buildHint(result.lastError);
                        });
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              'Queue: ishladi=${result.processed}, yuborildi=${result.sent}, '
                              'xato=${result.failed}, navbat=${result.pending}'
                              '${result.lastError == null ? '' : '\\n${result.lastError}'}',
                            ),
                          ),
                        );
                      },
                child: const Text('Send now'),
              ),
            ],
          ),
          const SizedBox(height: 16),
          _QueueControls(
            stats: _stats,
            loading: _loadingQueue,
            onRefresh: () => _loadQueue(context),
            onRetryAll: () => _retryAll(context),
            onClearFailed: () => _clearFailed(context),
            onClearAll: () => _clearAll(context),
          ),
          const SizedBox(height: 12),
          Expanded(
            child: _QueueList(items: _items),
          ),
        ],
      ),
    );
  }

  String? _buildHint(String? error) {
    if (error == null || error.isEmpty) return null;
    if (error.contains('Operation not permitted')) {
      return 'Internet bloklangan bo‘lishi mumkin. macOS Firewall yoki tarmoq cheklovi tekshiring.';
    }
    if (error.contains('Connection failed')) {
      return 'Internet yo‘q yoki Telegram domeni bloklangan. api.telegram.org ni tekshiring.';
    }
    if (error.contains('http_401')) {
      return 'Bot token noto‘g‘ri.';
    }
    if (error.contains('http_403')) {
      return 'Botga yozilmagan chat yoki ruxsat yo‘q.';
    }
    return null;
  }

  Future<void> _loadQueue(BuildContext context) async {
    setState(() => _loadingQueue = true);
    final queue = context.read<TelegramQueueService>();
    final stats = await queue.fetchStats();
    final items = await queue.fetchItems();
    if (!mounted) return;
    setState(() {
      _stats = stats;
      _items = items;
      _loadingQueue = false;
    });
  }

  Future<void> _retryAll(BuildContext context) async {
    final queue = context.read<TelegramQueueService>();
    await queue.retryAll();
    await _loadQueue(context);
  }

  Future<void> _clearFailed(BuildContext context) async {
    final queue = context.read<TelegramQueueService>();
    await queue.clearFailed();
    await _loadQueue(context);
  }

  Future<void> _clearAll(BuildContext context) async {
    final queue = context.read<TelegramQueueService>();
    await queue.clearAll();
    await _loadQueue(context);
  }
}

class _QueueControls extends StatelessWidget {
  const _QueueControls({
    required this.stats,
    required this.loading,
    required this.onRefresh,
    required this.onRetryAll,
    required this.onClearFailed,
    required this.onClearAll,
  });

  final TelegramQueueStats? stats;
  final bool loading;
  final VoidCallback onRefresh;
  final VoidCallback onRetryAll;
  final VoidCallback onClearFailed;
  final VoidCallback onClearAll;

  @override
  Widget build(BuildContext context) {
    final pending = stats?.pending ?? 0;
    final sent = stats?.sent ?? 0;
    return Row(
      children: [
        Text('Queue: pending=$pending, sent=$sent'),
        const SizedBox(width: 12),
        OutlinedButton(
          onPressed: loading ? null : onRefresh,
          child: Text(loading ? 'Yuklanmoqda...' : 'Refresh'),
        ),
        const SizedBox(width: 8),
        OutlinedButton(
          onPressed: loading ? null : onRetryAll,
          child: const Text('Retry all'),
        ),
        const SizedBox(width: 8),
        OutlinedButton(
          onPressed: loading ? null : onClearFailed,
          child: const Text('Clear failed'),
        ),
        const SizedBox(width: 8),
        OutlinedButton(
          onPressed: loading ? null : onClearAll,
          child: const Text('Clear all'),
        ),
      ],
    );
  }
}

class _QueueList extends StatelessWidget {
  const _QueueList({required this.items});

  final List<TelegramQueueItem> items;

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) {
      return const Center(child: Text('Queue bo‘sh.'));
    }
    final format = DateFormat('dd.MM.yyyy HH:mm');
    return ListView.separated(
      itemCount: items.length,
      separatorBuilder: (_, __) => const Divider(),
      itemBuilder: (context, index) {
        final item = items[index];
        final created = format.format(
          DateTime.fromMillisecondsSinceEpoch(item.createdAt),
        );
        final nextTry = item.nextTryAt == null
            ? '-'
            : format.format(
                DateTime.fromMillisecondsSinceEpoch(item.nextTryAt!),
              );
        return ListTile(
          title: Text('${item.type} • ${item.status} • #${item.id}'),
          subtitle: Text('created: $created | attempts: ${item.attempts} | next: $nextTry'),
          trailing: item.lastError == null
              ? null
              : SizedBox(
                  width: 260,
                  child: Text(
                    item.lastError!,
                    style: const TextStyle(color: Colors.red),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
        );
      },
    );
  }
}
