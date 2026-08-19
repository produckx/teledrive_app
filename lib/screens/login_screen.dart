import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../utils/constants.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _emailController = TextEditingController();
  final _emailPasswordController = TextEditingController();
  final _nameController = TextEditingController();
  bool _showRegister = false;

  @override
  void dispose() {
    _emailController.dispose();
    _emailPasswordController.dispose();
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _accountLogin() async {
    final auth = context.read<AuthProvider>();
    final email = _emailController.text.trim();
    final password = _emailPasswordController.text;
    if (email.isEmpty || password.isEmpty) {
      _showError('Vui lòng nhập email và mật khẩu');
      return;
    }
    final ok = await auth.accountLogin(email, password);
    if (!ok && mounted) {
      _showError(auth.error ?? 'Đăng nhập thất bại');
    }
  }

  Future<void> _accountRegister() async {
    final auth = context.read<AuthProvider>();
    final email = _emailController.text.trim();
    final password = _emailPasswordController.text;
    if (email.isEmpty || password.length < 6) {
      _showError('Email không hợp lệ hoặc mật khẩu < 6 ký tự');
      return;
    }
    final ok = await auth.accountRegister(
      email: email,
      password: password,
      fullName: _nameController.text.trim().isEmpty ? null : _nameController.text.trim(),
    );
    if (ok && mounted) {
      _showError('Đăng ký thành công! Tài khoản cần admin kích hoạt trước khi đăng nhập.');
      setState(() => _showRegister = false);
    } else if (mounted) {
      _showError(auth.error ?? 'Đăng ký thất bại');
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
                    const Icon(Icons.send, size: 64, color: Color(0xFF0088CC)),
                    const SizedBox(height: 12),
                    Text(
                      AppConstants.appName,
                      textAlign: TextAlign.center,
                      style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Đăng nhập để sử dụng ổ đĩa đám mây',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Colors.grey.shade600, fontSize: 13),
                    ),
                    const SizedBox(height: 24),

                    // ===== ĐĂNG NH�ẬP / ĐĂNG KÝ TÀI KHOẢN =====
                    if (_showRegister) ...[
                      TextField(
                        controller: _nameController,
                        decoration: const InputDecoration(
                          labelText: 'Họ và tên (tùy chọn)',
                          border: OutlineInputBorder(),
                          isDense: true,
                        ),
                      ),
                      const SizedBox(height: 8),
                    ],
                    TextField(
                      controller: _emailController,
                      keyboardType: TextInputType.emailAddress,
                      decoration: const InputDecoration(
                        labelText: 'Email',
                        border: OutlineInputBorder(),
                        isDense: true,
                      ),
                    ),
                    const SizedBox(height: 8),
                    TextField(
                      controller: _emailPasswordController,
                      obscureText: true,
                      decoration: const InputDecoration(
                        labelText: 'Mật khẩu',
                        border: OutlineInputBorder(),
                        isDense: true,
                      ),
                    ),
                    if (_showRegister) ...[
                      const SizedBox(height: 8),
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: Colors.amber.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Text(
                          'Sau khi đăng ký, tài khoản bị tạm khóa và phải được quản trị viên kích hoạt trước khi đăng nhập.',
                          style: TextStyle(fontSize: 12, color: Colors.amber),
                        ),
                      ),
                    ],

                    if (auth.error != null) ...[
                      const SizedBox(height: 12),
                      Text(
                        auth.error!,
                        style: const TextStyle(color: Colors.red, fontSize: 12),
                        textAlign: TextAlign.center,
                      ),
                    ],

                    const SizedBox(height: 20),
                    FilledButton(
                      onPressed: auth.isLoading
                          ? null
                          : (_showRegister ? _accountRegister : _accountLogin),
                      style: FilledButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 14),
                      ),
                      child: auth.isLoading
                          ? const SizedBox(
                              height: 20,
                              width: 20,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : Text(
                              _showRegister ? 'Đăng ký' : 'Đăng nhập',
                              style: const TextStyle(fontWeight: FontWeight.bold),
                            ),
                    ),

                    const SizedBox(height: 8),
                    TextButton(
                      onPressed: () => setState(() => _showRegister = !_showRegister),
                      child: Text(_showRegister
                          ? 'Đã có tài khoản? Đăng nhập'
                          : 'Chưa có tài khoản? Đăng ký'),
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