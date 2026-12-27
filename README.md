# parrot-bspwm

Entorno de escritorio ligero con **bspwm** para **Parrot OS**: ventanas en mosaico, terminal transparente y atajos de teclado, con un instalador automático.

![Tres terminales transparentes en mosaico](capturas/terminales.png)

![Menú de programas abierto con super + d](capturas/menu.png)

## Instalación

```bash
git clone https://github.com/darlinsa99-glitch/parrot-bspwm.git
cd parrot-bspwm
./install.sh
```

Al terminar, cierra la sesión y elige **bspwm** en la pantalla de inicio.

El instalador:

1. Instala con `apt` solo los programas que te falten.
2. Descarga la fuente Hack Nerd Font y comprueba su suma SHA-256.
3. Guarda un respaldo de los archivos que va a reemplazar.
4. Copia las configuraciones en `~/.config`.
5. Añade una línea al final de `~/.bashrc` para que `ls` muestre iconos. El resto del archivo no cambia.

No lo ejecutes con `sudo`: pedirá la contraseña cuando la necesite.

| Opción | Qué hace |
|---|---|
| `-y`, `--si` | No pregunta antes de empezar |
| `--sin-paquetes` | Copia solo las configuraciones |
| `--sin-fuente` | No descarga la fuente |
| `--restaurar` | Vuelve a la configuración que tenías antes |

## Qué incluye

| Programa | Para qué sirve |
|---|---|
| bspwm | Gestor de ventanas |
| sxhkd | Atajos de teclado |
| kitty | Terminal |
| picom | Transparencia |
| rofi | Menú de programas |
| feh | Fondo de pantalla |
| flameshot | Capturas de pantalla |
| i3lock-fancy | Bloqueo de pantalla |
| ImageMagick | Imagen del bloqueo de pantalla |
| lsd | `ls` con iconos |

## Atajos principales

`super` es la tecla de Windows.

| Atajo | Acción |
|---|---|
| `super + Enter` | Abrir la terminal |
| `super + d` | Menú de programas |
| `super + q` | Cerrar la ventana |
| `super + 1…0` | Ir a un escritorio |
| `super + shift + 1…0` | Enviar la ventana a un escritorio |
| `super + flechas` | Cambiar de ventana |
| `super + shift + flechas` | Intercambiar ventanas |
| `super + alt + flechas` | Cambiar el tamaño |
| `super + ctrl + flechas` | Mover una ventana flotante |
| `super + t` / `s` / `f` | Mosaico / flotante / pantalla completa |
| `super + shift + i` | Captura de pantalla |
| `super + shift + f` | Abrir Firefox |
| `super + shift + x` | Bloquear la pantalla |
| `super + shift + r` | Reiniciar bspwm |
| `super + shift + q` | Cerrar la sesión |

La lista completa está en [`config/sxhkd/sxhkdrc`](config/sxhkd/sxhkdrc).

## Personalizar

- **Fondo:** reemplaza `~/.config/bspwm/fondo.jpg` y pulsa `super + shift + r`.
- **Transparencia:** cambia `background_opacity` en `~/.config/kitty/kitty.conf` (`0` transparente, `1` opaco) y abre otra terminal.
- **Colores de la terminal:** `~/.config/kitty/color.ini`.
- **`ls` con iconos:** los alias están en `~/.config/parrot-bspwm/alias.bash`. Para usar el `ls` original, escribe `\ls`; para quitarlos, borra ese archivo y abre otra terminal.

## Problemas frecuentes

- **La terminal no es transparente:** comprueba que picom esté corriendo con `pgrep picom`.
- **Va lento en una máquina virtual:** activa la aceleración 3D o sube `background_opacity` a `1`.
- **La pantalla no se bloquea:** `i3lock-fancy` necesita ImageMagick y falla con `graphicsmagick-imagemagick-compat`. El instalador lo reemplaza; si usaste `--sin-paquetes`, ejecuta `sudo apt install imagemagick`.

## Licencia

[MIT](LICENSE). Hack Nerd Font se descarga de [Nerd Fonts](https://github.com/ryanoasis/nerd-fonts) y tiene su propia licencia.

`bspwmrc` y `sxhkdrc` parten de los ejemplos de [bspwm](https://github.com/baskerville/bspwm) (BSD de 2 cláusulas, © Bastien Dejean).
