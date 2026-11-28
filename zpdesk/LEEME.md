# ZPDesk

ZPDesk es la versión de [RustDesk](https://github.com/rustdesk/rustdesk) de Zetrum Perú. Se publica con la misma licencia, AGPL-3.0.

Qué cambia frente a RustDesk:

- Nombre e iconos de ZPDesk.
- Servidor de ID, llave y servidor de cuentas por defecto (multiservis.site).
- Identificador de paquete propio en Android (`pe.zetrumperu.zpdesk`) y nombre propio en Windows, para instalarlo junto a RustDesk.
- La biblioteca común sale de `ergwinrojasojeda/zpdesk-hbb_common` (rama `zpdesk`).

Herramientas de esta carpeta:

- `aplicar.sh` vuelve a aplicar la marca sobre una versión nueva de RustDesk.
- `marca/` tiene los iconos y `generar_marca.py` los rehace a partir de `icono-512.png`.
