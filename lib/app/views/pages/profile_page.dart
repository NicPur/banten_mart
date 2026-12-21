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

  Future<void> _showPasswordDialog(
    BuildContext context,
    AuthController auth,
  ) async {
    final hasPassword = auth.hasPassword.value;
    final result = await showDialog<_PasswordResult>(
      context: context,
      builder: (ctx) => _PasswordDialog(hasPassword: hasPassword),
    );
    if (result == null || !context.mounted) return;

    final ok = hasPassword
        ? await auth.changePassword(
            currentPassword: result.currentPassword,
            newPassword: result.newPassword,
          )
        : await auth.createPassword(result.newPassword);
    if (ok && context.mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Kata sandi berhasil disimpan.')));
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
              OutlinedButton.icon(
                onPressed: auth.isBusy.value
                    ? null
                    : () => _showPasswordDialog(context, auth),
                icon: const Icon(Icons.lock_outline, size: 18),
                label: Text(
                  auth.hasPassword.value
                      ? 'Ganti Kata Sandi'
                      : 'Buat Kata Sandi',
                ),
              ),
              const SizedBox(height: 12),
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

class _PasswordResult {
  final String currentPassword;
  final String newPassword;

  const _PasswordResult({required this.currentPassword, required this.newPassword});
}

class _PasswordDialog extends StatefulWidget {

  final bool hasPassword;

  const _PasswordDialog({required this.hasPassword});

  @override
  State<_PasswordDialog> createState() => _PasswordDialogState();
}

class _PasswordDialogState extends State<_PasswordDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _currentCtrl;
  late final TextEditingController _newCtrl;
  late final TextEditingController _confirmCtrl;

  @override
  void initState() {
    super.initState();
    _currentCtrl = TextEditingController();
    _newCtrl = TextEditingController();
    _confirmCtrl = TextEditingController();
  }

  @override
  void dispose() {
    _currentCtrl.dispose();
    _newCtrl.dispose();
    _confirmCtrl.dispose();
    super.dispose();
  }

  String? _validateNew(String? value) {
    if (value == null || value.isEmpty) return 'Kata sandi wajib diisi';
    if (value.length < 6) return 'Minimal 6 karakter';
    return null;
  }

  void _submit() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    Navigator.of(context).pop(
      _PasswordResult(
        currentPassword: widget.hasPassword ? _currentCtrl.text : '',
        newPassword: _newCtrl.text,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(
        widget.hasPassword ? 'Ganti Kata Sandi' : 'Buat Kata Sandi',
      ),
      content: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (widget.hasPassword) ...[
              TextFormField(
                controller: _currentCtrl,
                obscureText: true,
                decoration: const InputDecoration(
                  labelText: 'Kata sandi saat ini',
                  border: OutlineInputBorder(),
                ),
                validator: (v) =>
                    (v == null || v.isEmpty) ? 'Wajib diisi' : null,
              ),
              const SizedBox(height: 12),
            ],
            TextFormField(
              controller: _newCtrl,
              obscureText: true,
              decoration: InputDecoration(
                labelText: widget.hasPassword
                    ? 'Kata sandi baru'
                    : 'Kata sandi baru',
                border: const OutlineInputBorder(),
              ),
              validator: _validateNew,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _confirmCtrl,
              obscureText: true,
              decoration: const InputDecoration(
                labelText: 'Ulangi kata sandi baru',
                border: OutlineInputBorder(),
              ),
              validator: (v) {
                if (v == null || v.isEmpty) return 'Wajib diisi';
                if (v != _newCtrl.text) return 'Kata sandi tidak sama';
                return null;
              },
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Batal'),
        ),
        FilledButton(onPressed: _submit, child: const Text('Simpan')),
      ],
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
