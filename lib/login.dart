import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:tubes_mobapp/RegisterPage.dart';
import 'package:tubes_mobapp/ResetPasswordPage.dart';
import 'package:local_auth/local_auth.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class LoginPage extends StatefulWidget {
  @override
  _LoginPageState createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  bool _isLoading = false;
  bool _obscurePassword = true;
  final LocalAuthentication auth = LocalAuthentication();
  final FlutterSecureStorage _secureStorage = const FlutterSecureStorage();

  // Fungsi untuk autentikasi menggunakan sidik jari
  Future<void> _authenticateWithBiometrics() async {
    try {
      final bool canAuthenticateWithBiometrics = await auth.canCheckBiometrics;
      final bool canAuthenticate =
          canAuthenticateWithBiometrics || await auth.isDeviceSupported();
      if (!canAuthenticate) {
        _showSnackBar(
          'Biometric authentication tidak tersedia di perangkat ini.',
          Colors.orange,
        );
        return;
      }
      final bool didAuthenticate = await auth.authenticate(
        localizedReason: 'Silakan pindai sidik jari Anda untuk masuk',
        biometricOnly: true,
      );
      if (didAuthenticate) {
        // Ambil email dan password dari Secure Storage
        final savedEmail = await _secureStorage.read(key: 'saved_email');
        final savedPassword = await _secureStorage.read(key: 'saved_password');
        if (savedEmail != null &&
            savedEmail.isNotEmpty &&
            savedPassword != null &&
            savedPassword.isNotEmpty) {
          setState(() {
            _isLoading = true;
          });
          try {
            // Lakukan proses login di balik layar
            final response = await Supabase.instance.client.auth
                .signInWithPassword(email: savedEmail, password: savedPassword);
            if (response.user != null) {
              _showSnackBar('Login sidik jari berhasil!', Colors.green);
            }
          } catch (e) {
            _showSnackBar(
              'Gagal login: Kredensial tidak valid atau berubah.',
              Colors.red,
            );
          } finally {
            setState(() {
              _isLoading = false;
            });
          }
        } else {
          _showSnackBar(
            'Sidik jari belum didaftarkan. Silakan login manual dan daftarkan di menu Profil.',
            Colors.orange,
          );
        }
      }
    } on PlatformException catch (e) {
      _showSnackBar('Error Biometric: ${e.message}', Colors.red);
    }
  }

  Future<void> _login() async {
    if (_emailController.text.isEmpty || _passwordController.text.isEmpty) {
      _showSnackBar('Please fill all fields', Colors.red);
      return;
    }
    setState(() {
      _isLoading = true;
    });
    try {
      final response = await Supabase.instance.client.auth.signInWithPassword(
        email: _emailController.text.trim(),
        password: _passwordController.text,
      );
      if (response.user != null) {
        _showSnackBar('Login successful!', Colors.green);
      }
    } catch (e) {
      if (e is AuthException) {
        if (e.message.toLowerCase().contains('invalid login credentials') ||
            e.message.toLowerCase().contains('user not found')) {
          _showSnackBar('Anda belum memiliki akun, silahkan daftar terlebih dahulu', Colors.red);
        } else {
          _showSnackBar('Login failed: ${e.message}', Colors.red);
        }
      } else {
        _showSnackBar('Login failed: ${e.toString()}', Colors.red);
      }
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  void _showSnackBar(String message, Color color) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: color,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Center(
            child: SingleChildScrollView(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.account_circle, size: 100, color: Colors.blue),

                  const SizedBox(height: 20),

                  const Text(
                    "Login",
                    style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
                  ),

                  const SizedBox(height: 30),

                  TextField(
                    controller: _emailController,
                    keyboardType: TextInputType.emailAddress,
                    decoration: const InputDecoration(
                      labelText: "Email",
                      border: OutlineInputBorder(),
                    ),
                  ),

                  const SizedBox(height: 15),

                  TextField(
                    controller: _passwordController,
                    obscureText: _obscurePassword,
                    decoration: InputDecoration(
                      labelText: "Password",
                      border: const OutlineInputBorder(),
                      suffixIcon: IconButton(
                        icon: Icon(
                          _obscurePassword
                              ? Icons.visibility
                              : Icons.visibility_off,
                        ),
                        onPressed: () {
                          setState(() {
                            _obscurePassword = !_obscurePassword;
                          });
                        },
                      ),
                    ),
                  ),

                  const SizedBox(height: 25),

                  Row(
                    children: [
                      Expanded(
                        child: SizedBox(
                          height: 50,
                          child: ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.blue,
                              foregroundColor: Colors.white,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(4),
                              ),
                            ),
                            onPressed: _isLoading ? null : _login,
                            child: _isLoading
                                ? const SizedBox(
                                    height: 20,
                                    width: 20,
                                    child: CircularProgressIndicator(
                                      color: Colors.white,
                                      strokeWidth: 2,
                                    ),
                                  )
                                : const Text("Login"),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      IconButton(
                        icon: const Icon(
                          Icons.fingerprint,
                          size: 36,
                          color: Colors.blue,
                        ),
                        onPressed: _isLoading
                            ? null
                            : _authenticateWithBiometrics,
                        tooltip: "Login dengan Sidik Jari",
                      ),
                    ],
                  ),

                  const SizedBox(height: 15),

                  TextButton(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => ResetPasswordPage(),
                        ),
                      );
                    },
                    child: const Text("Forgot Password?"),
                  ),

                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Text("Belum punya akun?"),
                      TextButton(
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => RegisterPage(),
                            ),
                          );
                        },
                        child: const Text("Register"),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }
}
