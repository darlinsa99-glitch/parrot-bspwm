#!/usr/bin/env bash
# Instala el entorno bspwm en Parrot OS (y otras distribuciones con apt).
set -euo pipefail

REPO="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
DESTINO="$HOME/.config"
RESPALDOS="$HOME/.local/share/parrot-bspwm/respaldos"

FUENTE_VERSION="v3.5.1"
FUENTE_URL="https://github.com/ryanoasis/nerd-fonts/releases/download/$FUENTE_VERSION/Hack.tar.xz"
FUENTE_SHA256="cdd389472e10e2261520140ff1b382b4f8a226af5fd0b2735b975d31151d9c3c"

# comando:paquete. Solo se instalan los paquetes cuyo comando no existe.
PROGRAMAS=(
	bspwm:bspwm sxhkd:sxhkd kitty:kitty picom:picom rofi:rofi feh:feh
	flameshot:flameshot i3lock-fancy:i3lock-fancy lsd:lsd
	curl:curl xz:xz-utils fc-cache:fontconfig
)

ARCHIVOS=(
	bspwm/bspwmrc
	bspwm/scripts/bspwm_resize
	bspwm/fondo.jpg
	sxhkd/sxhkdrc
	kitty/kitty.conf
	kitty/color.ini
	picom/picom.conf
	parrot-bspwm/alias.bash
)

# Linea que se anade a ~/.bashrc para cargar los alias. No hace nada si el archivo no existe.
LINEA_ALIAS='[ ! -f ~/.config/parrot-bspwm/alias.bash ] || . ~/.config/parrot-bspwm/alias.bash # parrot-bspwm'

PAQUETES=1
FUENTE=1
PREGUNTAR=1
RESTAURAR=0
TEMPORAL=""

info()  { printf '\033[1;36m[*]\033[0m %s\n' "$*"; }
bien()  { printf '\033[1;32m[+]\033[0m %s\n' "$*"; }
aviso() { printf '\033[1;33m[!]\033[0m %s\n' "$*" >&2; }
error() { printf '\033[1;31m[x]\033[0m %s\n' "$*" >&2; exit 1; }

ayuda() {
	cat <<'EOF'
Uso: ./install.sh [opciones]

  -y, --si          No preguntar antes de empezar
  --sin-paquetes    Copiar solo las configuraciones
  --sin-fuente      No descargar Hack Nerd Font
  --restaurar       Volver a la configuracion que tenias antes de instalar
  -h, --ayuda       Mostrar esta ayuda
EOF
}

confirmar() {
	[ "$PREGUNTAR" -eq 1 ] || return 0
	local r=""
	read -r -p "$1 [s/N] " r || true
	case "$r" in [sSyY]*) return 0 ;; *) echo "Cancelado, no se cambio nada."; exit 0 ;; esac
}

instalar_paquetes() {
	local par faltan=()
	for par in "${PROGRAMAS[@]}"; do
		command -v "${par%%:*}" > /dev/null || faltan+=("${par#*:}")
	done
	# i3lock-fancy no funciona con el "convert" de GraphicsMagick ni sin la fuente del texto
	if [[ "$(convert -version 2> /dev/null || true)" != *"Version: ImageMagick"* ]]; then
		faltan+=(imagemagick)
		if dpkg -s graphicsmagick-imagemagick-compat > /dev/null 2>&1; then
			aviso "ImageMagick reemplazara a graphicsmagick-imagemagick-compat. GraphicsMagick no se quita."
		fi
	fi
	if [[ "$(fc-list : family 2> /dev/null || true)" != *"DejaVu Sans"* ]]; then
		faltan+=(fonts-dejavu-core)
	fi
	if [ "${#faltan[@]}" -eq 0 ]; then
		bien "Todos los programas ya estan instalados"
		return
	fi
	info "Instalando: ${faltan[*]}"
	sudo apt-get update
	sudo apt-get install -y --no-install-recommends "${faltan[@]}"
	bien "Programas instalados"
}

instalar_fuente() {
	local dir="$HOME/.local/share/fonts/HackNerdFont"
	if [[ "$(fc-list : family 2> /dev/null || true)" == *"Hack Nerd Font Mono"* ]]; then
		bien "Hack Nerd Font ya esta instalada"
		return
	fi
	info "Descargando Hack Nerd Font $FUENTE_VERSION"
	TEMPORAL="$(mktemp -d)"
	if ! curl -fL --retry 2 -o "$TEMPORAL/Hack.tar.xz" "$FUENTE_URL"; then
		aviso "No se pudo descargar la fuente. El entorno funciona igual, sin sus iconos."
		return
	fi
	if ! echo "$FUENTE_SHA256  $TEMPORAL/Hack.tar.xz" | sha256sum -c --status; then
		aviso "La fuente descargada no coincide con la suma esperada. No se instala."
		return
	fi
	mkdir -p "$dir"
	tar -xJf "$TEMPORAL/Hack.tar.xz" -C "$dir"
	fc-cache -f "$dir"
	bien "Fuente instalada"
}

copiar_configuracion() {
	local f origen destino respaldo="" cambios=0
	for f in "${ARCHIVOS[@]}"; do
		origen="$REPO/config/$f"
		destino="$DESTINO/$f"
		cmp -s "$origen" "$destino" && continue
		if [ -z "$respaldo" ]; then
			mkdir -p "$RESPALDOS"
			respaldo="$(mktemp -d "$RESPALDOS/$(date +%Y%m%d-%H%M%S)-XXXX")"
		fi
		if [ -e "$destino" ] || [ -L "$destino" ]; then
			mkdir -p "$respaldo/archivos/$(dirname "$f")"
			cp -a "$destino" "$respaldo/archivos/$f"
		else
			echo "$f" >> "$respaldo/nuevos"
		fi
		mkdir -p "$(dirname "$destino")"
		# Si era un enlace simbolico, se reemplaza el enlace y no el archivo al que apunta
		cp --remove-destination "$origen" "$destino"
		cambios=$((cambios + 1))
	done
	chmod +x "$DESTINO/bspwm/bspwmrc" "$DESTINO/bspwm/scripts/bspwm_resize"
	if [ "$cambios" -eq 0 ]; then
		bien "La configuracion ya estaba al dia"
	else
		bien "$cambios archivos copiados. Respaldo en: $respaldo"
	fi
}

activar_alias() {
	local bashrc="$HOME/.bashrc"
	grep -qxF -- "$LINEA_ALIAS" "$bashrc" 2> /dev/null && return
	# Si la ultima linea no termina en salto, se anade antes para no juntarlas
	if [ -s "$bashrc" ] && [ -n "$(tail -c 1 "$bashrc")" ]; then echo >> "$bashrc"; fi
	printf '%s\n' "$LINEA_ALIAS" >> "$bashrc"
	bien "Alias de lsd activados en ~/.bashrc"
}

desactivar_alias() {
	local bashrc="$HOME/.bashrc" resto
	grep -qxF -- "$LINEA_ALIAS" "$bashrc" 2> /dev/null || return 0
	resto="$(mktemp)"
	grep -vxF -- "$LINEA_ALIAS" "$bashrc" > "$resto" || true
	# Se escribe dentro del archivo para conservar sus permisos y enlaces
	cat "$resto" > "$bashrc"
	rm -f "$resto"
}

restaurar() {
	local r="" d f
	# Los nombres empiezan por la fecha: el ultimo del listado es el mas reciente
	for d in "$RESPALDOS"/*/; do [ -d "$d" ] && r="${d%/}"; done
	[ -n "$r" ] || error "No hay ningun respaldo en $RESPALDOS"
	confirmar "Se restaurara $r. Se perderan los cambios posteriores a esa instalacion. Continuar?"
	if [ -d "$r/archivos" ]; then
		(cd "$r/archivos" && find . \( -type f -o -type l \) -print0) |
			while IFS= read -r -d '' f; do
				mkdir -p "$(dirname "$DESTINO/$f")"
				cp -a --remove-destination "$r/archivos/$f" "$DESTINO/$f"
			done
	fi
	if [ -f "$r/nuevos" ]; then
		while IFS= read -r f; do rm -f "$DESTINO/$f"; done < "$r/nuevos"
	fi
	[ -e "$DESTINO/parrot-bspwm/alias.bash" ] || desactivar_alias
	mkdir -p "$RESPALDOS/../restaurados"
	mv "$r" "$RESPALDOS/../restaurados/"
	bien "Configuracion anterior restaurada. Los programas instalados no se quitan."
}

while [ $# -gt 0 ]; do
	case "$1" in
		-y | --si) PREGUNTAR=0 ;;
		--sin-paquetes) PAQUETES=0 ;;
		--sin-fuente) FUENTE=0 ;;
		--restaurar) RESTAURAR=1 ;;
		-h | --ayuda | --help) ayuda; exit 0 ;;
		*) ayuda >&2; error "Opcion desconocida: $1" ;;
	esac
	shift
done

trap '[ -z "$TEMPORAL" ] || rm -rf "$TEMPORAL"' EXIT

[ "$(id -u)" -ne 0 ] || error "No lo ejecutes como root ni con sudo: pedira permisos cuando haga falta."

if [ "$RESTAURAR" -eq 1 ]; then
	restaurar
	exit 0
fi

if [ "$PAQUETES" -eq 1 ]; then
	command -v apt-get > /dev/null || error "Este instalador necesita apt. Usa --sin-paquetes para copiar solo las configuraciones."
	grep -qs '^ID=parrot' /etc/os-release || aviso "Esto no es Parrot OS. Puede funcionar, pero no esta probado."
fi

echo "Se instalara el entorno bspwm para el usuario $(id -un):"
[ "$PAQUETES" -eq 0 ] || echo "  - programas que falten, con apt (pedira tu contrasena de sudo)"
[ "$FUENTE" -eq 0 ] || echo "  - la fuente Hack Nerd Font, si no la tienes"
echo "  - configuraciones en $DESTINO (con respaldo de las que ya tengas)"
echo "  - una linea en ~/.bashrc para que ls muestre iconos con lsd"
confirmar "Continuar?"

if [ "$PAQUETES" -eq 1 ]; then instalar_paquetes; fi
if [ "$FUENTE" -eq 1 ]; then instalar_fuente; fi
copiar_configuracion
activar_alias

echo
bien "Listo. Cierra la sesion y elige \"bspwm\" en la pantalla de inicio."
echo "    super + Enter abre la terminal y super + d el menu de programas."
