import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:volleyscan_mobile/screens/dashboard_screen.dart';
import 'package:volleyscan_mobile/screens/entrenador/entrenador_shell.dart';
import '../services/api_service.dart';
import '../services/google_auth_service.dart';
import '../services/session_validator.dart';
import '../theme/app_theme.dart';
import '../widgets/auth/auth_logo.dart';
import '../widgets/auth/register_form_card.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  static const bool _enableGoogleLogin = false;
  static final RegExp _emailRegex = RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$');

  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _lastCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _passCtrl = TextEditingController();
  final _confirmCtrl = TextEditingController();

  bool _obscure = true;
  bool _obscureConfirm = true;
  bool _loading = false;

  String? _nameError, _lastError, _emailError, _passError, _confirmError;

  static final _nameFormatters = <TextInputFormatter>[
    LengthLimitingTextInputFormatter(100),
  ];
  static final _emailFormatters = <TextInputFormatter>[
    FilteringTextInputFormatter.deny(RegExp(r'\s')),
    LengthLimitingTextInputFormatter(150),
  ];
  static final _passFormatters = <TextInputFormatter>[
    LengthLimitingTextInputFormatter(72),
  ];

  @override
  void dispose() {
    _nameCtrl.dispose();
    _lastCtrl.dispose();
    _emailCtrl.dispose();
    _passCtrl.dispose();
    _confirmCtrl.dispose();
    super.dispose();
  }

  bool _validate() {
    String? nameErr, lastErr, emailErr, passErr, confirmErr;
    final nombre = _nameCtrl.text.trim();
    final apellido = _lastCtrl.text.trim();
    final email = _emailCtrl.text.trim();
    final password = _passCtrl.text;
    final confirm = _confirmCtrl.text;

    if (nombre.isEmpty) nameErr = 'El nombre es obligatorio.';
    if (apellido.isEmpty) lastErr = 'El apellido es obligatorio.';
    if (email.isEmpty) {
      emailErr = 'El correo es obligatorio.';
    } else if (!_emailRegex.hasMatch(email)) {
      emailErr = 'Introduce un correo válido.';
    }
    if (password.isEmpty) {
      passErr = 'La contraseña es obligatoria.';
    } else if (password.length < 8) {
      passErr = 'Mínimo 8 caracteres.';
    }
    if (confirm.isEmpty) {
      confirmErr = 'Confirma tu contraseña.';
    } else if (confirm != password) {
      confirmErr = 'Las contraseñas no coinciden.';
    }

    setState(() {
      _nameError = nameErr;
      _lastError = lastErr;
      _emailError = emailErr;
      _passError = passErr;
      _confirmError = confirmErr;
    });

    return nameErr == null &&
        lastErr == null &&
        emailErr == null &&
        passErr == null &&
        confirmErr == null;
  }

  String? _campoError(dynamic datos, String campo) {
    if (datos is! Map) return null;
    final valor = datos[campo];
    if (valor is List && valor.isNotEmpty) return valor.first.toString();
    if (valor is String && valor.isNotEmpty) return valor;
    return null;
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    if (_loading || !_validate()) return;

    setState(() {
      _loading = true;
      _nameError = null;
      _lastError = null;
      _emailError = null;
      _passError = null;
      _confirmError = null;
    });

    try {
      final usuario = await ApiService().registro(
        _nameCtrl.text.trim(),
        _lastCtrl.text.trim(),
        _emailCtrl.text.trim(),
        _passCtrl.text,
      );
      await SessionValidator.setRememberSession(true);
      if (!mounted) return;
      final nombre = (usuario['nombre'] ?? _nameCtrl.text.trim()).toString();
      showAppToast(
        context,
        '✓ Cuenta creada. ¡Bienvenido/a, $nombre!',
        type: 'success',
      );
      await Future.delayed(const Duration(milliseconds: 500));
      if (!mounted) return;
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (_) => DashboardScreen(userName: nombre)),
        (route) => false,
      );
    } on ApiException catch (err) {
      if (!mounted) return;
      if (err.statusCode == 400 || err.statusCode == 409) {
        final nameErr = _campoError(err.data, 'nombre');
        final lastErr = _campoError(err.data, 'apellido');
        var emailErr = _campoError(err.data, 'email');
        final passErr = _campoError(err.data, 'password');
        if (err.statusCode == 409 && emailErr == null) {
          emailErr = 'Ese correo ya está registrado.';
        }
        final hayCampo = nameErr != null || lastErr != null || emailErr != null || passErr != null;
        setState(() {
          _nameError = nameErr;
          _lastError = lastErr;
          _emailError = emailErr;
          _passError = passErr;
        });
        showAppToast(
          context,
          hayCampo ? 'Revisa los datos del formulario.' : err.message,
          type: 'error',
        );
      } else {
        showAppToast(context, err.message, type: 'error');
      }
    } catch (_) {
      if (!mounted) return;
      showAppToast(context, 'No se pudo conectar con el servidor.', type: 'error');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _handleGoogleRegister() async {
    if (_loading) return;
    setState(() => _loading = true);
    try {
      final usuario = await GoogleAuthService.signInWithGoogle();
      if (!mounted || usuario == null) return;
      await SessionValidator.setRememberSession(true);
      if (!mounted) return;
      final rol = (usuario['rol'] ?? '').toString().trim().toLowerCase();
      final nombre = (usuario['nombre'] ?? '').toString().trim();
      final destino = rol == 'entrenador'
          ? const EntrenadorShell()
          : DashboardScreen(userName: nombre);
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (_) => destino),
        (route) => false,
      );
    } on ApiException catch (err) {
      if (mounted) showAppToast(context, err.message, type: 'error');
    } catch (_) {
      if (mounted) {
        showAppToast(context, 'No se pudo continuar con Google.', type: 'error');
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
                    RegisterFormCard(
                      formKey: _formKey,
                      nameCtrl: _nameCtrl,
                      lastCtrl: _lastCtrl,
                      emailCtrl: _emailCtrl,
                      passCtrl: _passCtrl,
                      confirmCtrl: _confirmCtrl,
                      nameFormatters: _nameFormatters,
                      emailFormatters: _emailFormatters,
                      passFormatters: _passFormatters,
                      obscure: _obscure,
                      obscureConfirm: _obscureConfirm,
                      loading: _loading,
                      enableGoogleLogin: _enableGoogleLogin,
                      nameError: _nameError,
                      lastError: _lastError,
                      emailError: _emailError,
                      passError: _passError,
                      confirmError: _confirmError,
                      cardPadding: cardPadding,
                      onClearNameError: () {
                        if (_nameError != null) setState(() => _nameError = null);
                      },
                      onClearLastError: () {
                        if (_lastError != null) setState(() => _lastError = null);
                      },
                      onClearEmailError: () {
                        if (_emailError != null) setState(() => _emailError = null);
                      },
                      onPassChanged: (value) {
                        final c = _confirmCtrl.text;
                        final nextErr = c.isNotEmpty
                            ? (c == value ? null : 'Las contraseñas no coinciden.')
                            : _confirmError;
                        if (_passError != null || nextErr != _confirmError) {
                          setState(() {
                            _passError = null;
                            _confirmError = nextErr;
                          });
                        }
                      },
                      onConfirmChanged: (value) {
                        final nextErr = value.isEmpty
                            ? null
                            : (value == _passCtrl.text
                                ? null
                                : 'Las contraseñas no coinciden.');
                        if (nextErr != _confirmError) {
                          setState(() => _confirmError = nextErr);
                        }
                      },
                      onToggleObscure: () => setState(() => _obscure = !_obscure),
                      onToggleObscureConfirm: () =>
                          setState(() => _obscureConfirm = !_obscureConfirm),
                      onSubmit: _submit,
                      onGoogleRegister: _handleGoogleRegister,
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
