import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';

class TgConnectScreen extends StatefulWidget {
  const TgConnectScreen({Key? key}) : super(key: key);

  @override
  State<TgConnectScreen> createState() => _TgConnectScreenState();
}

class _TgConnectScreenState extends State<TgConnectScreen> {
  final _phoneController = TextEditingController();
  final _codeController = TextEditingController();
  final _passwordController = TextEditingController();
  final _apiIdController = TextEditingController();
  final _apiHashController = TextEditingController();

  @override
  void dispose() {
    _phoneController.dispose();
    _codeController.dispose();
    _passwordController.dispose();
    _apiIdController.dispose();
    _apiHashController.dispose();
    super.dispose();
  }

  Future<void> _sendCode() async {
    final auth = context.read<AuthProvider>();
    final phone = _phoneController.text.trim();
    if (phone.isEmpty) {
      _showError('Vui lòng nhập số điện thoại Telegram');
      return;
    }
    int? apiId = int.tryParse(_apiIdController.text.trim());
    String? apiHash = _apiHashController.text.trim().isNotEmpty
        ? _apiHashController.text.trim()
        : null;
    final ok = await auth.sendCode(phone: phone, apiId: apiId, apiHash: apiHash);
    if (!ok && mounted) {
      _showError(auth.error ?? 'Không thể gửi mã. Kiểm tra lại API ID/Hash.');
    }
  }

  Future<void> _verifyCode() async {
    final auth = context.read<AuthProvider>();
    final code = _codeController.text.trim();
    if (code.isEmpty) {
      _showError('Vui lòng nhập mã xác thực');
      return;
    }
    final success = await auth.signInCode(code);
    if (success) {
      if (mounted) Navigator.pop(context);
    } else if (auth.authStep != 'password' && mounted) {
      _showError(auth.error ?? 'Mã không đúng');
    }
  }

  Future<void> _verifyPassword() async {
    final auth = context.read<AuthProvider>();
    final password = _passwordController.text;
    if (password.isEmpty) {
      _showError('Vui lòng nhập mật khẩu 2FA');
      return;
    }
    final success = await auth.checkPassword(password);
    if (success && mounted) {
      Navigator.pop(context);
    } else if (mounted) {
      _showError(auth.error ?? 'Mật khẩu không đúng');
    }
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: Colors.red),
    );
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();

    return Scaffold(
      appBar: AppBar(title: const Text('Kết nối tài khoản Telegram')),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(28),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Icon(Icons.telegram, size: 64, color: Color(0xFF0088CC)),
                    const SizedBox(height: 12),
                    const Text(
                      'Admin chỉ cần kết nối Telegram MỘT LẦN.\nSession sẽ được chia sẻ cho toàn bộ người dùng.',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 13, color: Colors.black54),
                    ),
                    const SizedBox(height: 24),

                    if (auth.authStep == null) ...[
                      TextField(
                        controller: _phoneController,
                        keyboardType: TextInputType.phone,
                        decoration: const InputDecoration(
                          labelText: 'Số điện thoại Telegram',
                          border: OutlineInputBorder(),
                          isDense: true,
                          hintText: '+84912345678',
                        ),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Expanded(
                            child: TextField(
                              controller: _apiIdController,
                              keyboardType: TextInputType.number,
                              decoration: const InputDecoration(
                                labelText: 'API ID (tùy chọn)',
                                border: OutlineInputBorder(),
                                isDense: true,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: TextField(
                              controller: _apiHashController,
                              decoration: const InputDecoration(
                                labelText: 'API Hash (tùy chọn)',
                                border: OutlineInputBorder(),
                                isDense: true,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ] else if (auth.authStep == 'code') ...[
                      const Text(
                        'Nhập mã xác thực từ Telegram',
                        style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        controller: _codeController,
                        keyboardType: TextInputType.number,
                        textAlign: TextAlign.center,
                        style: const TextStyle(fontSize: 22, letterSpacing: 6),
                        decoration: const InputDecoration(
                          labelText: 'Mã OTP',
                          border: OutlineInputBorder(),
                          isDense: true,
                        ),
                      ),
                      TextButton(
                        onPressed: () {
                          context.read<AuthProvider>().resetAuthStep();
                          setState(() {});
                        },
                        child: const Text('Trở lại'),
                      ),
                    ] else ...[
                      const Text(
                        'Tài khoản có bảo mật 2 lớp (2FA)',
                        style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        controller: _passwordController,
                        obscureText: true,
                        decoration: const InputDecoration(
                          labelText: 'Mật khẩu 2FA',
                          border: OutlineInputBorder(),
                          isDense: true,
                        ),
                      ),
                    ],

                    const SizedBox(height: 20),
                    FilledButton(
                      onPressed: auth.authStep == 'code'
                          ? _verifyCode
                          : auth.authStep == 'password'
                              ? _verifyPassword
                              : _sendCode,
                      child: auth.authStep == null
                          ? const Text('Gửi mã xác thực')
                          : auth.authStep == 'code'
                              ? const Text('Xác nhận mã')
                              : const Text('Hoàn tất'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}