import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../controllers/auth_controller.dart';
import '../../routes/app_routes.dart';

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  Future<void> _showEditNameDialog(
    BuildContext context,
    AuthController auth,
  ) async {
    final newName = await showDialog<String>(
      context: context,
      builder: (ctx) => _EditNameDialog(
        initialName: auth.user.value?.name ?? '',
      ),
    );

    if (newName != null && newName.trim().isNotEmpty) {
      await auth.updateName(newName);
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = Get.find<AuthController>();

    return Scaffold(
      appBar: AppBar(title: const Text('Profil')),
      body: Obx(() {
        final user = auth.user.value;
        if (user == null) {
          return const Center(child: Text('Belum masuk.'));
        }

        return SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 12),
              const Center(
                child: CircleAvatar(
                  radius: 44,
                  backgroundColor: Color(0xFFC1E2FF),
                  child: Icon(
                    Icons.person,
                    size: 48,
                    color: Color(0xFF125EAD),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Flexible(
                    child: Text(
                      user.name,
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF132C4A),
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  IconButton(
                    icon: const Icon(
                      Icons.edit_outlined,
                      size: 18,
                      color: Color(0xFF125EAD),
                    ),
                    tooltip: 'Ubah nama',
                    onPressed: auth.isBusy.value
                        ? null
                        : () => _showEditNameDialog(context, auth),
                  ),
                ],
              ),
              Center(
                child: Text(
                  user.email,
                  style: const TextStyle(
                    fontSize: 14,
                    color: Color(0xFF486078),
                  ),
                ),
              ),
              const SizedBox(height: 10),
              Center(
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFF0A6),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    user.isSeller ? 'Akun Penjual' : 'Akun Pembeli',
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF132C4A),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 24),
              const Divider(color: Color(0xFFDCE7F1)),
              const SizedBox(height: 16),
              FilledButton.icon(
                style: FilledButton.styleFrom(
                  backgroundColor: const Color(0xFF125EAD),
                  minimumSize: const Size.fromHeight(48),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                onPressed: auth.isBusy.value
                    ? null
                    : () async {
                        await auth.logout();
                        Get.offAllNamed(AppRoutes.login);
                      },
                icon: const Icon(Icons.logout),
                label: const Text('Keluar'),
              ),
              const SizedBox(height: 12),
              const Text(
                'Terhubung ke Firebase Authentication.',
                style: TextStyle(fontSize: 12, color: Color(0xFF486078)),
              ),
            ],
          ),
        );
      }),
    );
  }
}

class _EditNameDialog extends StatefulWidget {
  final String initialName;

  const _EditNameDialog({required this.initialName});

  @override
  State<_EditNameDialog> createState() => _EditNameDialogState();
}

class _EditNameDialogState extends State<_EditNameDialog> {
  late final TextEditingController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = TextEditingController(text: widget.initialName);
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Ubah Nama'),
      content: TextField(
        controller: _ctrl,
        autofocus: true,
        textCapitalization: TextCapitalization.words,
        decoration: const InputDecoration(
          labelText: 'Nama Lengkap',
          border: OutlineInputBorder(),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Batal'),
        ),
        FilledButton(
          onPressed: () => Navigator.of(context).pop(_ctrl.text.trim()),
          child: const Text('Simpan'),
        ),
      ],
    );
  }
}