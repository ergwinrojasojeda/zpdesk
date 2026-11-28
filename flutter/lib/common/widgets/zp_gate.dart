// ZPDesk: para controlar otros equipos hay que iniciar sesión con la cuenta de ZPDesk.
// El equipo propio sigue pudiendo recibir ayuda (ID y contraseña) sin sesión.
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../common.dart';
import '../../models/platform_model.dart';
import 'login.dart';

const _zpPanel = 'https://multiservis.site/zpdesk/panel/';

bool zpSinSesion() =>
    gFFI.userModel.userName.value.isEmpty &&
    bind.mainGetLocalOption(key: 'access_token') == '';

Widget zpGate(Widget child) {
  return Obx(() => zpSinSesion() ? const _ZpGate() : child);
}

class _ZpGate extends StatelessWidget {
  const _ZpGate({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 360),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.lock_outline, size: 44, color: MyTheme.accent),
              const SizedBox(height: 14),
              Text('Inicia sesión en ZPDesk',
                  textAlign: TextAlign.center,
                  style: tema.textTheme.titleLarge
                      ?.copyWith(fontWeight: FontWeight.w600)),
              const SizedBox(height: 8),
              Text(
                  'Para conectarte a otros equipos entra con el correo y la contraseña de tu cuenta.',
                  textAlign: TextAlign.center,
                  style: tema.textTheme.bodyMedium),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                height: 42,
                child: ElevatedButton(
                  onPressed: () => loginDialog(),
                  child: const Text('Iniciar sesión'),
                ),
              ),
              const SizedBox(height: 8),
              TextButton(
                onPressed: () => launchUrl(Uri.parse(_zpPanel),
                    mode: LaunchMode.externalApplication),
                child: const Text('Crear una cuenta'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
