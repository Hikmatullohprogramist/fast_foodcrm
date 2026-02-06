import 'package:file_selector/file_selector.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../../../core/db/app_database.dart';

class BackupRestoreTab extends StatefulWidget {
  const BackupRestoreTab({super.key});

  @override
  State<BackupRestoreTab> createState() => _BackupRestoreTabState();
}

class _BackupRestoreTabState extends State<BackupRestoreTab> {
  bool _isBusy = false;
  String? _lastMessage;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Backup / Restore',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 12),
          if (_lastMessage != null)
            Text(_lastMessage!, style: const TextStyle(color: Colors.blueGrey)),
          const SizedBox(height: 12),
          Row(
            children: [
              ElevatedButton.icon(
                onPressed: _isBusy ? null : () => _backup(context),
                icon: const Icon(Icons.download),
                label: const Text('Backup qilish'),
              ),
              const SizedBox(width: 12),
              OutlinedButton.icon(
                onPressed: _isBusy ? null : () => _restore(context),
                icon: const Icon(Icons.upload),
                label: const Text('Restore qilish'),
              ),
            ],
          ),
          const SizedBox(height: 12),
          const Text(
            'Eslatma: Restore qilganda mavjud ma\'lumotlar almashtiriladi.',
            style: TextStyle(color: Colors.redAccent),
          ),
        ],
      ),
    );
  }

  Future<void> _backup(BuildContext context) async {
    setState(() => _isBusy = true);
    try {
      String? targetPath;
      try {
        final saveFile = await getSaveLocation(
          suggestedName: 'fast_foodcrm_backup.db',
          acceptedTypeGroups: [
            const XTypeGroup(label: 'SQLite DB', extensions: ['db']),
          ],
        );
        targetPath = saveFile?.path;
      } catch (e) {
        targetPath = await _fallbackBackupPath();
        _lastMessage =
            'File selector ishlamadi. Default backup path ishlatildi.';
      }
      if (targetPath == null) {
        setState(() => _isBusy = false);
        return;
      }
      final db = context.read<AppDatabase>();
      await db.backupTo(targetPath);
      if (!mounted) return;
      setState(() => _lastMessage = 'Backup tayyor: $targetPath');
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Backup saqlandi.')));
    } catch (e) {
      if (!mounted) return;
      setState(() => _lastMessage = 'Xato: $e');
    } finally {
      if (mounted) setState(() => _isBusy = false);
    }
  }

  Future<void> _restore(BuildContext context) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Restore tasdiqlash'),
        content: const Text(
          'Mavjud ma\'lumotlar almashtiriladi. Davom etamizmi?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Bekor'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Ha, restore'),
          ),
        ],
      ),
    );
    if (confirm != true) return;

    setState(() => _isBusy = true);
    try {
      String? sourcePath;
      try {
        final file = await openFile(
          acceptedTypeGroups: [
            const XTypeGroup(label: 'SQLite DB', extensions: ['db']),
          ],
        );
        sourcePath = file?.path;
      } catch (e) {
        sourcePath = await _promptPath(context, title: 'Restore fayl yo‘li');
        _lastMessage =
            'File selector ishlamadi. Fayl yo‘lini qo‘lda kiriting.';
      }
      if (sourcePath == null || sourcePath.trim().isEmpty) {
        setState(() => _isBusy = false);
        return;
      }
      final db = context.read<AppDatabase>();
      await db.restoreFrom(sourcePath);
      if (!mounted) return;
      setState(() => _lastMessage = 'Restore tugadi: $sourcePath');
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Restore yakunlandi.')));
    } catch (e) {
      if (!mounted) return;
      setState(() => _lastMessage = 'Xato: $e');
    } finally {
      if (mounted) setState(() => _isBusy = false);
    }
  }

  Future<String?> _fallbackBackupPath() async {
    final dir = await getApplicationDocumentsDirectory();
    final exportDir = p.join(dir.path, 'exports');
    return p.join(exportDir, 'fast_foodcrm_backup.db');
  }

  Future<String?> _promptPath(BuildContext context,
      {required String title}) async {
    final controller = TextEditingController();
    final path = await showDialog<String?>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(labelText: 'Fayl yo‘li'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Bekor'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, controller.text.trim()),
            child: const Text('OK'),
          ),
        ],
      ),
    );
    return path;
  }
}
