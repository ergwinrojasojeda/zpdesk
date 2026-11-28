// ZPDesk: la aplicación se usa con una cuenta. Al abrir se ve una animación corta con la marca
// y, si no hay sesión, una pantalla que pide correo y contraseña antes de mostrar lo demás.
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_hbb/common/hbbs/hbbs.dart';
import 'package:get/get.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../common.dart';
import '../../models/platform_model.dart';

const _zpPanel = 'https://multiservis.site/zpdesk/panel/';
const _zpAzul = Color(0xFF0873F6);
const _zpNoche = Color(0xFF06113A);

bool _zpPresentado = false;

bool zpSinSesion() =>
    gFFI.userModel.userName.value.isEmpty &&
    bind.mainGetLocalOption(key: 'access_token') == '';

Widget zpGate(Widget child) => _ZpGate(child: child);

class _ZpGate extends StatefulWidget {
  final Widget child;
  const _ZpGate({Key? key, required this.child}) : super(key: key);

  @override
  State<_ZpGate> createState() => _ZpGateState();
}

class _ZpGateState extends State<_ZpGate> with SingleTickerProviderStateMixin {
  late final AnimationController _anim;
  bool _presentando = !_zpPresentado;

  @override
  void initState() {
    super.initState();
    _anim = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 1300));
    if (_presentando) {
      _zpPresentado = true;
      _anim.forward();
      Future.delayed(const Duration(milliseconds: 1900), () {
        if (mounted) setState(() => _presentando = false);
      });
    }
  }

  @override
  void dispose() {
    _anim.dispose();
    super.dispose();
  }

  Widget _presentacion() {
    final escala = Tween<double>(begin: 0.6, end: 1.0).animate(CurvedAnimation(
        parent: _anim,
        curve: const Interval(0.0, 0.6, curve: Curves.easeOutBack)));
    final icono = CurvedAnimation(
        parent: _anim, curve: const Interval(0.0, 0.4, curve: Curves.easeOut));
    final texto = CurvedAnimation(
        parent: _anim, curve: const Interval(0.45, 1.0, curve: Curves.easeOut));
    return Container(
      key: const ValueKey('zp-presentacion'),
      color: _zpNoche,
      alignment: Alignment.center,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          FadeTransition(
            opacity: icono,
            child: ScaleTransition(scale: escala, child: loadIcon(96)),
          ),
          const SizedBox(height: 18),
          FadeTransition(
            opacity: texto,
            child: RichText(
              text: const TextSpan(
                style: TextStyle(
                    fontSize: 30,
                    fontWeight: FontWeight.w700,
                    color: Colors.white),
                children: [
                  TextSpan(
                      text: 'ZP', style: TextStyle(color: Color(0xFF3D9BFF))),
                  TextSpan(text: 'Desk'),
                ],
              ),
            ),
          ),
          const SizedBox(height: 6),
          FadeTransition(
            opacity: texto,
            child: const Text('Zetrum Perú',
                style: TextStyle(fontSize: 13, color: Color(0xFFA9BEDF))),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 350),
      child: _presentando
          ? _presentacion()
          : Obx(() => zpSinSesion()
              ? const _ZpIngreso(key: ValueKey('zp-ingreso'))
              : KeyedSubtree(
                  key: const ValueKey('zp-app'), child: widget.child)),
    );
  }
}

class _ZpIngreso extends StatefulWidget {
  const _ZpIngreso({Key? key}) : super(key: key);

  @override
  State<_ZpIngreso> createState() => _ZpIngresoState();
}

class _ZpIngresoState extends State<_ZpIngreso> {
  final _correo = TextEditingController();
  final _clave = TextEditingController();
  final _focoClave = FocusNode();
  bool _enviando = false;
  bool _oculta = true;
  String _error = '';

  @override
  void dispose() {
    _correo.dispose();
    _clave.dispose();
    _focoClave.dispose();
    super.dispose();
  }

  Future<void> _entrar() async {
    if (_enviando) return;
    final correo = _correo.text.trim();
    if (correo.isEmpty || _clave.text.isEmpty) {
      setState(() => _error = 'Escribe tu correo y tu contraseña.');
      return;
    }
    setState(() {
      _enviando = true;
      _error = '';
    });
    String error = '';
    try {
      final resp = await gFFI.userModel.login(LoginRequest(
          username: correo,
          password: _clave.text,
          id: await bind.mainGetMyId(),
          uuid: await bind.mainGetUuid(),
          autoLogin: true,
          type: HttpType.kAuthReqTypeAccount));
      if (resp.type == HttpType.kAuthResTypeToken &&
          resp.access_token != null) {
        await bind.mainSetLocalOption(
            key: 'access_token', value: resp.access_token!);
        await bind.mainSetLocalOption(
            key: 'user_info', value: jsonEncode(resp.user ?? {}));
        gFFI.userModel.refreshCurrentUser();
      } else {
        error = 'No se pudo iniciar sesión. Intenta de nuevo.';
      }
    } on RequestException catch (e) {
      error = e.cause.isEmpty
          ? 'No se pudo iniciar sesión (${e.statusCode}).'
          : e.cause;
    } catch (e) {
      error = 'No hay conexión con el servidor. Revisa tu internet.';
    }
    if (mounted) {
      setState(() {
        _enviando = false;
        _error = error;
      });
    }
  }

  InputDecoration _campo(String etiqueta, IconData icono, {Widget? sufijo}) {
    return InputDecoration(
      labelText: etiqueta,
      prefixIcon: Icon(icono, size: 20),
      suffixIcon: sufijo,
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
    );
  }

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    return Container(
      color: _zpNoche,
      alignment: Alignment.center,
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 360),
          child: Material(
            color: tema.scaffoldBackgroundColor,
            borderRadius: BorderRadius.circular(16),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(24, 26, 24, 18),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  loadIcon(56),
                  const SizedBox(height: 12),
                  Text('Inicia sesión en ZPDesk',
                      textAlign: TextAlign.center,
                      style: tema.textTheme.titleLarge
                          ?.copyWith(fontWeight: FontWeight.w700)),
                  const SizedBox(height: 4),
                  Text('Entra con el correo y la contraseña de tu cuenta.',
                      textAlign: TextAlign.center,
                      style: tema.textTheme.bodySmall),
                  const SizedBox(height: 20),
                  TextField(
                    controller: _correo,
                    autofocus: true,
                    enabled: !_enviando,
                    keyboardType: TextInputType.emailAddress,
                    textInputAction: TextInputAction.next,
                    decoration: _campo('Correo', Icons.mail_outline),
                    onSubmitted: (_) => _focoClave.requestFocus(),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _clave,
                    focusNode: _focoClave,
                    enabled: !_enviando,
                    obscureText: _oculta,
                    textInputAction: TextInputAction.done,
                    decoration: _campo('Contraseña', Icons.lock_outline,
                        sufijo: IconButton(
                          icon: Icon(
                              _oculta
                                  ? Icons.visibility
                                  : Icons.visibility_off,
                              size: 20),
                          onPressed: () => setState(() => _oculta = !_oculta),
                        )),
                    onSubmitted: (_) => _entrar(),
                  ),
                  if (_error.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.only(top: 12),
                      child: Text(_error,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                              color: Color(0xFFE5484D), fontSize: 13)),
                    ),
                  const SizedBox(height: 18),
                  SizedBox(
                    width: double.infinity,
                    height: 44,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _zpAzul,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10)),
                      ),
                      onPressed: _enviando ? null : _entrar,
                      child: _enviando
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(strokeWidth: 2))
                          : const Text('Ingresar',
                              style: TextStyle(fontWeight: FontWeight.w600)),
                    ),
                  ),
                  const SizedBox(height: 6),
                  TextButton(
                    onPressed: () => launchUrl(Uri.parse(_zpPanel),
                        mode: LaunchMode.externalApplication),
                    child: const Text('Crear una cuenta'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
