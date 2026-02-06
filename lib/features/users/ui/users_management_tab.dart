import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/ui/touch_input_field.dart';
import '../../../core/ui/touch_keyboard.dart';
import '../../auth/model/app_user.dart';
import '../model/user_account.dart';
import '../state/users_controller.dart';

class UsersManagementTab extends StatefulWidget {
  const UsersManagementTab({super.key});

  @override
  State<UsersManagementTab> createState() => _UsersManagementTabState();
}

class _UsersManagementTabState extends State<UsersManagementTab> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<UsersController>().load();
    });
  }

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<UsersController>();

    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Userlar',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
              ),
              ElevatedButton.icon(
                onPressed: () => _showUserDialog(context),
                icon: const Icon(Icons.add),
                label: const Text('User qo‘shish'),
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (controller.errorMessage != null)
            Text(
              controller.errorMessage!,
              style: const TextStyle(color: Colors.red),
            ),
          const SizedBox(height: 8),
          Expanded(
            child: ListView.separated(
              itemCount: controller.users.length,
              separatorBuilder: (_, __) => const Divider(),
              itemBuilder: (context, index) {
                final user = controller.users[index];
                return ListTile(
                  title: Text(user.name),
                  subtitle: Text(
                    user.role == UserRole.admin ? 'Admin' : 'Oshpaz',
                  ),
                  leading: CircleAvatar(
                    child: Text(user.name.isEmpty ? '?' : user.name[0]),
                  ),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Switch(
                        value: user.isActive,
                        onChanged: (value) => controller.setActive(
                          id: user.id,
                          isActive: value,
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.edit),
                        onPressed: () => _showUserDialog(context, user: user),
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

  Future<void> _showUserDialog(BuildContext context,
      {UserAccount? user}) async {
    final nameController = TextEditingController(text: user?.name ?? '');
    final pinController = TextEditingController();
    var role = user?.role ?? UserRole.cashier;
    var isActive = user?.isActive ?? true;

    await showDialog<void>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text(user == null ? 'User qo‘shish' : 'Userni tahrirlash'),
          content: SizedBox(
            width: 480,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TouchInputField(
                  controller: nameController,
                  keyboardType: TouchKeyboardType.alpha,
                  labelText: 'Ism',
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<UserRole>(
                  value: role,
                  items: const [
                    DropdownMenuItem(
                      value: UserRole.admin,
                      child: Text('Admin'),
                    ),
                    DropdownMenuItem(
                      value: UserRole.cashier,
                      child: Text('Oshpaz'),
                    ),
                  ],
                  onChanged: (value) {
                    if (value == null) return;
                    role = value;
                  },
                  decoration: const InputDecoration(labelText: 'Role'),
                ),
                const SizedBox(height: 12),
                TouchInputField(
                  controller: pinController,
                  keyboardType: TouchKeyboardType.numeric,
                  labelText: user == null ? 'PIN (4 raqam)' : 'Yangi PIN (ixtiyoriy)',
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
                final pin = pinController.text.trim();
                if (name.isEmpty) return;
                if (user == null && pin.length != 4) return;
                if (user == null) {
                  await context.read<UsersController>().addUser(
                        name: name,
                        role: role,
                        pin: pin,
                      );
                } else {
                  await context.read<UsersController>().updateUser(
                        id: user.id,
                        name: name,
                        role: role,
                        isActive: isActive,
                        newPin: pin.isEmpty ? null : pin,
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
