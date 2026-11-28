# Genera los archivos de marca de ZPDesk a partir del icono maestro (marca/icono-512.png). Se ejecuta a mano; lo generado se guarda en el repo.
import base64, io, os
from PIL import Image
D = os.path.join(os.path.dirname(os.path.abspath(__file__)), 'marca')
src = Image.open(os.path.join(D, 'icono-512.png')).convert('RGBA')
def t(n): return src.resize((n, n), Image.LANCZOS)
t(1024).save(f'{D}/icon-1024.png')
for n in (32, 64, 128, 256): t(n).save(f'{D}/{n}x{n}.png')
src.save(f'{D}/icon.ico', sizes=[(16, 16), (24, 24), (32, 32), (48, 48), (64, 64), (128, 128), (256, 256)])
src.save(f'{D}/tray-icon.ico', sizes=[(16, 16), (24, 24), (32, 32), (48, 48)])
b = io.BytesIO(); t(256).save(b, 'PNG')
open(f'{D}/icon.svg', 'w').write('<svg xmlns="http://www.w3.org/2000/svg" xmlns:xlink="http://www.w3.org/1999/xlink" width="256" height="256" viewBox="0 0 256 256">'
    f'<image width="256" height="256" xlink:href="data:image/png;base64,{base64.b64encode(b.getvalue()).decode()}"/></svg>')
# Android
# silueta de la Z (icono de notificación): sale de z.png, que tiene fondo transparente
_z = Image.open(os.path.join(D, 'z.png')).convert('RGBA'); _z.thumbnail((int(src.width * .8),) * 2, Image.LANCZOS)
alfa = Image.new('L', src.size, 0); alfa.paste(_z.getchannel('A'), ((src.width - _z.width) // 2, (src.height - _z.height) // 2))
for nombre, lado in (('mdpi', 48), ('hdpi', 72), ('xhdpi', 96), ('xxhdpi', 144), ('xxxhdpi', 192)):
    c = f'{D}/android/mipmap-{nombre}'; os.makedirs(c, exist_ok=True)
    t(lado).save(f'{c}/ic_launcher.png')
    m = Image.new('L', (lado * 4, lado * 4), 0)
    from PIL import ImageDraw
    ImageDraw.Draw(m).ellipse((0, 0, lado * 4 - 1, lado * 4 - 1), fill=255)
    r = t(lado); r.putalpha(m.resize((lado, lado), Image.LANCZOS)); r.save(f'{c}/ic_launcher_round.png')
    f = lado * 9 // 4; fg = Image.new('RGBA', (f, f), (0, 0, 0, 0)); k = int(f * 0.62); fg.paste(t(k), ((f - k) // 2, (f - k) // 2), t(k)); fg.save(f'{c}/ic_launcher_foreground.png')
    s = lado // 2; st = Image.new('LA', (s, s), (255, 0)); st.putalpha(alfa.resize((s, s), Image.LANCZOS)); st.save(f'{c}/ic_stat_logo.png')
print('marca generada')
