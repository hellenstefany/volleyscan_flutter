import 'package:flutter/material.dart';
import 'package:volleyscan_mobile/screens/dashboard_screen.dart';
import 'package:volleyscan_mobile/screens/entrenador/entrenador_shell.dart';
import '../services/api_service.dart';
import '../services/google_auth_service.dart';
import '../services/session_validator.dart';
import '../theme/app_theme.dart';
import '../widgets/auth/auth_logo.dart';
import '../widgets/auth/login_form_card.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  static const bool _enableGoogleLogin = false;
  static final RegExp _emailRegex = RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$');

  final _formKey = GlobalKey<FormState>();
  final _emailCtrl = TextEditingController();
  final _passCtrl = TextEditingController();

  bool _obscure = true;
  bool _remember = true;
  bool _loading = false;
  String? _emailError;
  String? _passError;

  @override
  void initState() {
    super.initState();
    _verificarSesionExistente();
  }

  @override
  void dispose() {
    _emailCtrl.dispose();
    _passCtrl.dispose();
    super.dispose();
  }

  Future<void> _verificarSesionExistente() async {
    final usuario = await SessionValidator.validateStoredSession();
    if (!mounted || usuario == null) return;
    final rol = (usuario['rol'] ?? '').toString().trim().toLowerCase();
    final nombre = (usuario['nombre'] ?? '').toString().trim();
    if (rol == 'entrenador') {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const EntrenadorShell()),
      );
    } else if (rol == 'atleta') {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => DashboardScreen(userName: nombre)),
      );
    }
  }

  bool _validate() {
    String? emailErr;
    String? passErr;

    final email = _emailCtrl.text.trim();
    final pass = _passCtrl.text;

    if (email.isEmpty) {
      emailErr = 'El correo es obligatorio.';
    } else if (!_emailRegex.hasMatch(email)) {
      emailErr = 'Introduce un correo válido.';
    }

    if (pass.isEmpty) {
      passErr = 'La contraseña es obligatoria.';
    } else if (pass.length < 6) {
      passErr = 'Mínimo 6 caracteres.';
    }

    setState(() {
      _emailError = emailErr;
      _passError = passErr;
    });

    return emailErr == null && passErr == null;
  }

  Future<void> _redirigirPorRol(Map<String, dynamic> usuario) async {
    final rol = (usuario['rol'] ?? '').toString().trim().toLowerCase();

    if (rol == 'admin') {
      await ApiService().cerrarSesionCompleta();
      if (!mounted) return;
      showAppToast(
        context,
        'Los administradores gestionan desde el panel web.',
        type: 'info',
      );
      return;
    }

    final nombre = (usuario['nombre'] ?? '').toString().trim();
    showAppToast(
      context,
      '✓ Bienvenido/a${nombre.isNotEmpty ? ', $nombre' : ''}. Redirigiendo…',
      type: 'success',
    );

    await Future.delayed(const Duration(milliseconds: 600));
    if (!mounted) return;

    if (rol == 'entrenador') {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const EntrenadorShell()),
      );
    } else {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => DashboardScreen(userName: nombre)),
      );
    }
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    if (_loading) return;
    if (!_validate()) return;

    setState(() {
      _loading = true;
      _emailError = null;
      _passError = null;
    });

    try {
      final usuario = await ApiService().login(
        _emailCtrl.text.trim(),
        _passCtrl.text,
      );
      await SessionValidator.setRememberSession(_remember);
      if (!mounted) return;
      await _redirigirPorRol(usuario);
    } on ApiException catch (err) {
      if (!mounted) return;
      if (err.statusCode == 400 || err.statusCode == 401) {
        setState(() {
          _emailError = 'Correo o contraseña incorrectos.';
          _passError = 'Correo o contraseña incorrectos.';
          _passCtrl.clear();
        });
      }
      showAppToast(context, err.message, type: 'error');
    } catch (_) {
      if (!mounted) return;
      showAppToast(
        context,
        'No se pudo conectar con el servidor.',
        type: 'error',
      );
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _handleGoogleLogin() async {
    if (_loading) return;
    setState(() => _loading = true);
    try {
      final usuario = await GoogleAuthService.signInWithGoogle();
      if (!mounted || usuario == null) return;
      await SessionValidator.setRememberSession(_remember);
      if (!mounted) return;
      await _redirigirPorRol(usuario);
    } on ApiException catch (err) {
      if (mounted) showAppToast(context, err.message, type: 'error');
    } catch (_) {
      if (mounted) {
        showAppToast(
          context,
          'No se pudo iniciar sesión con Google.',
          type: 'error',
        );
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.sizeOf(context).width;
    final cardPadding = screenWidth <= 480
        ? const EdgeInsets.all(25)
        : const EdgeInsets.all(40);

    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(gradient: AppGradients.background),
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 24),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 500),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const AuthLogo(),
                    const SizedBox(height: 20),
                    LoginFormCard(
                      formKey: _formKey,
                      emailCtrl: _emailCtrl,
                      passCtrl: _passCtrl,
                      obscure: _obscure,
                      remember: _remember,
                      loading: _loading,
                      enableGoogleLogin: _enableGoogleLogin,
                      emailError: _emailError,
                      passError: _passError,
                      cardPadding: cardPadding,
                      onToggleObscure: () =>
                          setState(() => _obscure = !_obscure),
                      onRememberChanged: (v) => setState(() => _remember = v),
                      onClearEmailError: () {
                        if (_emailError != null) {
                          setState(() => _emailError = null);
                        }
                      },
                      onClearPassError: () {
                        if (_passError != null) {
                          setState(() => _passError = null);
                        }
                      },
                      onSubmit: _submit,
                      onGoogleLogin: _handleGoogleLogin,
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
