#!/usr/bin/env bash
# ==================================================================
#  ESCAPE ROOM LINUX · «OPERACIÓN NOCHEBUENA»
#  Sistema de archivos (FHS) + cultura general navideña
#  Uso:   wget -qO- <URL>/escape.sh | sudo bash
#  Limpiar después:   sudo escape-limpiar
#  ARCHIVO GENERADO por construir.sh: edita fuentes/plantilla.sh y retos.txt
# ==================================================================
set -u

if [ "$(id -u)" -ne 0 ]; then
    echo "Hay que ejecutarlo con sudo:  wget -qO- <URL> | sudo bash"
    exit 1
fi

# ---------- Alumno/a que ha lanzado el script ----------
ALUMNO="${SUDO_USER:-}"
[ -z "$ALUMNO" ] && ALUMNO="$(logname 2>/dev/null || true)"
[ -z "$ALUMNO" ] && ALUMNO="root"
HOME_AL="$(getent passwd "$ALUMNO" | cut -d: -f6)"
[ -z "$HOME_AL" ] && HOME_AL="/root"
GRUPO_AL="$(id -gn "$ALUMNO" 2>/dev/null || echo root)"

# ---------- Requisitos ----------
for c in openssl sha256sum base64; do
    if ! command -v "$c" >/dev/null 2>&1; then
        echo "Instalando $c..."
        apt-get update -qq >/dev/null 2>&1; apt-get install -y -qq openssl coreutils >/dev/null 2>&1
    fi
done

# ---------- Rutas ----------
D_ETC=/etc/polonorte
D_LOG=/var/log/trineo.log
D_TMP=/tmp/chimenea
D_OPT=/opt/saco_regalos
D_ROOT=/root/caja_fuerte
D_SRV=/srv/almacen_juguetes
D_LIB=/var/lib/escape
BIN=/usr/local/bin

# ---------- Script de limpieza (se instala y se usa también ahora) ----------
cat > /usr/local/sbin/escape-limpiar <<'LIMPIAR'
#!/usr/bin/env bash
[ "$(id -u)" -ne 0 ] && { echo "Usa: sudo escape-limpiar"; exit 1; }
rm -rf /etc/polonorte /var/log/trineo.log /tmp/chimenea /opt/saco_regalos /root/caja_fuerte \
       /srv/almacen_juguetes /var/lib/escape /tmp/.escape_penal_* 2>/dev/null
rm -f /usr/local/bin/reto1 /usr/local/bin/reto2 /usr/local/bin/reto3 /usr/local/bin/salvar_navidad
for h in /root /home/*; do rm -f "$h/LEEME_NAVIDAD.txt" 2>/dev/null; done
echo "Escape room eliminado del sistema."
[ "${1:-}" = "--solo-datos" ] || rm -f /usr/local/sbin/escape-limpiar
LIMPIAR
chmod 755 /usr/local/sbin/escape-limpiar
/usr/local/sbin/escape-limpiar --solo-datos >/dev/null

# ---------- Código secreto (distinto en cada equipo) ----------
for i in 1 2 3 4 5 6; do eval "D$i=$(( RANDOM % 10 ))"; done
CODIGO="${D1}${D2}${D3}${D4}${D5}${D6}"
mkdir -p "$D_LIB"; chmod 755 "$D_LIB"
printf '%s' "escape-final-${CODIGO}" | sha256sum | cut -c1-64 > "$D_LIB/codigo.sha256"
echo "$CODIGO" > "$D_LIB/.codigo_profesor"; chmod 600 "$D_LIB/.codigo_profesor"
date +%s > "$D_LIB/inicio"
chmod 644 "$D_LIB/codigo.sha256" "$D_LIB/inicio"

# ==================================================================
#  PUNTO DE PARTIDA: ~/LEEME_NAVIDAD.txt
# ==================================================================
cat > "$HOME_AL/LEEME_NAVIDAD.txt" <<EOF
================================================================
        🎄  ESCAPE ROOM: OPERACIÓN NOCHEBUENA  🎄
================================================================
Polo Norte, 21 de diciembre. Faltan 3 días para el reparto.

Carbonilla, un elfo enfadado porque este año le ha tocado
envolver calcetines, ha bloqueado el servidor del trineo
(¡que, por supuesto, funciona con Linux!). Sin el CÓDIGO DE
ARRANQUE de 6 cifras, el trineo no despega y no hay regalos.

Carbonilla ha escondido el código en 6 CASCABELES repartidos
por el sistema de archivos. Cada cascabel tiene un dígito.
Por el camino, Papá Noel te pondrá 3 retos para comprobar
que eres un ayudante de confianza.

Reglas:
  · Solo se puede usar la TERMINAL (nada de explorador de archivos).
  · Anota cada dígito y su posición (Cascabel 1, Cascabel 2...).
  · Las pistas NO dicen la ruta: dicen PARA QUÉ SIRVE el directorio.
    Tú tienes que saber cuál es.

PRIMERA PISTA
  Carbonilla empezó por el TALLER DE CONFIGURACIÓN: el directorio
  donde Linux guarda los archivos de configuración del sistema
  (su nombre tiene solo 3 letras). Dentro hay una carpeta
  "polonorte". Mira bien... los elfos son expertos en esconderse.
================================================================
EOF
chown "$ALUMNO:$GRUPO_AL" "$HOME_AL/LEEME_NAVIDAD.txt"

# ==================================================================
#  CASCABEL 1 · /etc  (archivos ocultos: ls -a)
# ==================================================================
mkdir -p "$D_ETC"
echo "# Configuración de renos. Aquí no hay ningún cascabel." > "$D_ETC/renos.conf"
echo "Lista de niños buenos: ¡secreta! (y además aquí no está el cascabel)" > "$D_ETC/lista.txt"
echo "Carbonilla estuvo aquí. Los elfos se esconden detrás de un PUNTO..." > "$D_ETC/LEEME"
cat > "$D_ETC/.cascabel" <<EOF
🔔 ╔════════════════════════════════════════╗
     CASCABEL 1 · Dígito del código:  ${D1}
   ╚════════════════════════════════════════╝
Siguiente pista:
  El trineo apunta todo lo que le pasa en su DIARIO DE VUELO:
  un archivo de REGISTRO (log). Los registros viven dentro del
  directorio de DATOS VARIABLES, en su carpeta de logs.
  Busca "trineo.log". Tiene miles de líneas: no lo leas entero,
  BUSCA la línea que contiene la palabra CASCABEL.
EOF
chmod 755 "$D_ETC"; chmod 644 "$D_ETC"/* "$D_ETC/.cascabel"

# ==================================================================
#  CASCABEL 2 · /var/log  (grep)
# ==================================================================
SERV=(trineo reno-rodolfo reno-cometa fabrica-juguetes taller-envoltorio radar-chimeneas cocina-galletas gps-reparto)
MSG=("motor calentando" "nivel de zanahorias correcto" "regalo envuelto" "comprobando lista de niños"
     "temperatura exterior -32 C" "chimenea registrada" "galletas horneadas" "ruta optimizada")
LINEA_OK=$(( 1500 + RANDOM % 1500 ))
{
for ((i=1; i<=3000; i++)); do
    if [ "$i" -eq "$LINEA_OK" ]; then
        echo "Dec 21 10:$(printf %02d $((i%60))):00 polonorte carbonilla[666]: CASCABEL 2 = ${D2} | Siguiente: ejecuta el comando reto1"
    else
        s=${SERV[$((RANDOM % ${#SERV[@]}))]}; m=${MSG[$((RANDOM % ${#MSG[@]}))]}
        echo "Dec 21 $(printf %02d $((8+i/400))):$(printf %02d $((i%60))):$(printf %02d $((RANDOM%60))) polonorte ${s}[$((1000+RANDOM%9000))]: ${m}"
    fi
done
} > "$D_LOG"
chmod 644 "$D_LOG"

# ==================================================================
#  CASCABEL 3 · /tmp  (ls -lS, tail)
# ==================================================================
mkdir -p "$D_TMP"
GORDO=$(( 1 + RANDOM % 50 ))
for ((i=1; i<=50; i++)); do
    f="$D_TMP/calcetin_$(printf %02d $i).txt"
    if [ "$i" -eq "$GORDO" ]; then
        for ((j=1; j<=4000; j++)); do echo "carbón carbón carbón carbón $j"; done > "$f"
        cat >> "$f" <<EOF
🔔 CASCABEL 3 · Dígito: ${D3}  |  Siguiente: Carbonilla metió otro cascabel en el SACO DE REGALOS, que está en el directorio para SOFTWARE OPCIONAL de terceros. Dentro hay un programa para abrir el saco... pero no se deja ejecutar.
EOF
    else
        for ((j=1; j<=$((5 + RANDOM % 60)); j++)); do echo "una mandarina $j"; done > "$f"
        echo "Este calcetín solo tiene mandarinas. Busca el que más pesa." >> "$f"
    fi
done
chmod 755 "$D_TMP"; chmod 644 "$D_TMP"/*

# ==================================================================
#  CASCABEL 4 · /opt  (chmod +x)
# ==================================================================
mkdir -p "$D_OPT"
D4B64=$(printf '%s' "$D4" | base64)
cat > "$D_OPT/abrir_saco.sh" <<EOF
#!/usr/bin/env bash
if [ ! -x "\$0" ]; then
    echo "🚫 El saco está atado: este programa necesita PERMISO DE EJECUCIÓN."
    exit 1
fi
echo "🎁 ¡Saco abierto! Entre los regalos aparece un cascabel..."
echo "   🔔 CASCABEL 4 · Dígito: \$(echo $D4B64 | base64 -d)"
echo "   Siguiente: ejecuta el comando reto2"
EOF
chown -R "$ALUMNO:$GRUPO_AL" "$D_OPT"
chmod 755 "$D_OPT"; chmod 644 "$D_OPT/abrir_saco.sh"

# ==================================================================
#  CASCABEL 5 · /root  (sudo)
# ==================================================================
mkdir -p "$D_ROOT"
cat > "$D_ROOT/nota.txt" <<EOF
🎅 Bien hecho: has usado los poderes del superusuario (de Papá Noel).
🔔 CASCABEL 5 · Dígito: ${D5}

Siguiente pista:
  Carbonilla escondió la LLAVE DEL TRINEO ("llave_trineo.txt")
  en algún lugar del sistema. Ni él se acuerda de dónde.
  Encuéntrala BUSCANDO por nombre en todo el disco.
  (Truco: los mensajes de "Permiso denegado" se pueden mandar a /dev/null)
EOF
chmod 700 /root; chmod 700 "$D_ROOT"; chmod 600 "$D_ROOT/nota.txt"

# ==================================================================
#  CASCABEL 6 · /srv  (find)
# ==================================================================
for a in 2022 2023 2024 2025; do
  for m in pelotas munecas bicicletas consolas puzzles; do
    mkdir -p "$D_SRV/$a/$m"
    echo "inventario: 0 cascabeles" > "$D_SRV/$a/$m/inventario.txt"
  done
done
ESC_A=$(( 2022 + RANDOM % 4 )); TIPOS=(pelotas munecas bicicletas consolas puzzles)
ESC_M=${TIPOS[$((RANDOM % 5))]}
mkdir -p "$D_SRV/$ESC_A/$ESC_M/.cajon_secreto"
cat > "$D_SRV/$ESC_A/$ESC_M/.cajon_secreto/llave_trineo.txt" <<EOF
🗝  ¡Has encontrado la llave del trineo!
🔔 CASCABEL 6 · Dígito: ${D6}
Última prueba: ejecuta el comando reto3
EOF
chmod -R a+rX "$D_SRV"

# ==================================================================
#  RETOS DE CULTURA GENERAL (generados desde retos.txt)
# ==================================================================
instalar_reto() {  # $1 = nombre, $2 = contenido en base64
    echo "$2" | base64 -d > "$BIN/$1"; chmod 755 "$BIN/$1"
}
instalar_reto reto1 'IyEvdXNyL2Jpbi9lbnYgYmFzaApSRVRPPTEKUFJFR1VOVEFTPSggJCdcMzAyXDI3N0N1XDMwM1wyNDFudGFzIHV2YXMgc2UgdG9tYW4gZW4gRXNwYVwzMDNcMjYxYSBlbiBOb2NoZXZpZWphPycgJCdcMzAyXDI3N1F1XDMwM1wyNTEgZFwzMDNcMjU1YSBzZSBjZWxlYnJhIGVsIFNvcnRlbyBFeHRyYW9yZGluYXJpbyBkZSBsYSBMb3RlclwzMDNcMjU1YSBkZSBOYXZpZGFkPycgJCdcMzAyXDI3N0N1XDMwM1wyNDFsIGVzIGxhIGNhcGl0YWwgZGUgQXVzdHJhbGlhIChkb25kZSBsYSBOYXZpZGFkIGNhZSBlbiB2ZXJhbm8pPycgKQpPUENJT05FUz0oIDEwXHwxMlx8N1x8MjQgMjRcIGRlXCBkaWNpZW1icmVcfDZcIGRlXCBlbmVyb1x8MjJcIGRlXCBkaWNpZW1icmVcfDMxXCBkZVwgZGljaWVtYnJlICQnU1wzMDNcMjU1ZG5leXxNZWxib3VybmV8UGVydGh8Q2FuYmVycmEnICkKSEFTSEVTPSggMTZiNTk1OGVhNWJiYWQxMWNjZTY5ZGYzMGViYzUyYjM3ZGFhOTg4OWM2ZGFmNmJjMjY0MmQxNDFhMmMyOGFhYyAyZWJmYmViOGQ0NzI5ZmVmNGRkN2UyMmQxMWRiN2Y1MGQ1NTU4YzUyZmZkZjRmNDlkMGQ0ZjI2N2M1NDE5YjI1IDk3OWM5Zjc3ODA4YWIzNjU4ZjkzYmM1MmUwZGJhYjI4YjhlOGJhOGM4MmY5YTc4YjdjNDhkNGM2OWU2ODJlODMgKQpQUkVNSU89J1UyRnNkR1ZrWDEraHh2K3lzMGVOeUJod1RJYy96bENPZUdoaTNOUWRBMXpBUUpFaU5iOTNYeXNjanh5RkpKVDBZdTFUcmtWVUZUZlZiM2dvVGxjK0NtdlRwTlgvRkpFaGVmcW9zVFFmeS9RVkJqNmxpR2tqYUFKUTRMa1ErcjJmdTVTT0ZYR3BsaDcxR1REVi9MRStxclF2RHR4Y1BuNWJWTlV5RjI4b2pJQ0hKQmkxZWxGU2JlWE9JdVJCeG84OEJLbE9ONWlnNmIvM2kwdkttRlAxZXlHYXNVS0tNdjl6TS8vT2YrWldGNVV0NTkxbHM2Wko0bUNsV1hMd2lEelhpZ1BoZ0dtZFZYOGFNVFp6Ym8rSFJwdElzeSttL21pSWI4WUYzSVphUEJuc1ByaDRFWTcrUVNmRmRsMVdNY0lvQTBuSEs3a2h4WWdZa2J5QytsbjB3ZG5TRy9UTXBMcVhacG8wZFh4Wjc4M1oxVkdtTGduRnJzSnRlcS90K05iQUFkT1RxcTJ4VlZtaWpwT3k3SytKaHVxbHZPS2VqWXN6aSs4Q2RwaWtOOW1zV0VxRFdWNGF2NG1ha2I2TzZ5SVlkdC9PU1AzZUsvVmxod2dHMk1vVnFXT1pkVVJTVkMxVDhoV3JhMlovSVRkQzZFamlYQ3k4QzZCSUtzYTN4SGJuJwojIC0tLS0gTW90b3IgY29tw7puIGRlIGxvcyByZXRvcyAobm8gZWRpdGFyOyBsYXMgcHJlZ3VudGFzIGVzdMOhbiBlbiByZXRvcy50eHQpIC0tLS0KUEVOQUw9MTUgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICMgc2VndW5kb3MgZGUgcGVuYWxpemFjacOzbiBwb3IgZmFsbG8KQkxPUVVFTz0iL3RtcC8uZXNjYXBlX3BlbmFsX3JldG8ke1JFVE99IiAgICMgcGFyYSBxdWUgcmVsYW56YXIgbm8gc2FsdGUgbGEgcGVuYWxpemFjacOzbgoKQj0iXGVbMW0iOyBWPSJcZVszMm0iOyBSPSJcZVszMW0iOyBBPSJcZVszM20iOyBDPSJcZVszNm0iOyBOPSJcZVswbSIKCmhhc2goKSB7IHByaW50ZiAnJXMnICIkMSIgfCBzaGEyNTZzdW0gfCBjdXQgLWMxLTY0OyB9Cgplc3BlcmFyX3BlbmFsKCkgewogICAgbG9jYWwgYWhvcmEgZmluIHJlc3RvCiAgICBbIC1mICIkQkxPUVVFTyIgXSB8fCByZXR1cm4gMAogICAgZmluPSQoY2F0ICIkQkxPUVVFTyIgMj4vZGV2L251bGwpOyBhaG9yYT0kKGRhdGUgKyVzKQogICAgW1sgIiRmaW4iID1+IF5bMC05XSskIF1dIHx8IHJldHVybiAwCiAgICByZXN0bz0kKCggZmluIC0gYWhvcmEgKSkKICAgIHdoaWxlIFsgIiRyZXN0byIgLWd0IDAgXTsgZG8KICAgICAgICBwcmludGYgIlxyJHtSfeKPsyBQZW5hbGl6YWNpw7NuOiBlc3BlcmEgJTJkIHMuLi4ke059ICIgIiRyZXN0byIKICAgICAgICBzbGVlcCAxOyByZXN0bz0kKCggcmVzdG8gLSAxICkpCiAgICBkb25lCiAgICBwcmludGYgIlxyJTQwc1xyIiAiICIKICAgIHJtIC1mICIkQkxPUVVFTyIgMj4vZGV2L251bGwKfQoKcGVuYWxpemFyKCkgewogICAgZWNobyAkKCggJChkYXRlICslcykgKyBQRU5BTCApKSA+ICIkQkxPUVVFTyIgMj4vZGV2L251bGwKICAgIGVzcGVyYXJfcGVuYWwKfQoKY2xlYXIKZWNobyAtZSAiJHtDfSR7Qn3ilZTilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZcke059IgpwcmludGYgICIke0N9JHtCfeKVkSUtNDZz4pWRJHtOfVxuIiAiICAgUkVUTyAke1JFVE99IC0gUGFwYSBOb2VsIHByZWd1bnRhIgplY2hvIC1lICIke0N9JHtCfeKVmuKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVnSR7Tn0iCmVjaG8gLWUgIlJlc3BvbmRlIGVzY3JpYmllbmRvICR7Qn1hJHtOfSwgJHtCfWIke059LCAke0J9YyR7Tn0gbyAke0J9ZCR7Tn0geSBwdWxzYSBJbnRyby4iCmVjaG8gLWUgIkNhZGEgZmFsbG86ICR7Un0ke1BFTkFMfSBzIGRlIHBlbmFsaXphY2nDs24ke059LlxuIgoKZXNwZXJhcl9wZW5hbApDTEFWRT0iIgpmb3IgaSBpbiAiJHshUFJFR1VOVEFTW0BdfSI7IGRvCiAgICBuPSQoKCBpICsgMSApKQogICAgSUZTPSd8JyByZWFkIC1yIG9hIG9iIG9jIG9kIDw8PCAiJHtPUENJT05FU1skaV19IgogICAgd2hpbGUgdHJ1ZTsgZG8KICAgICAgICBlY2hvIC1lICIke0J9UHJlZ3VudGEgJHtufS8keyNQUkVHVU5UQVNbQF19OiAke1BSRUdVTlRBU1skaV19JHtOfSIKICAgICAgICBlY2hvICIgICBhKSAkb2EiCiAgICAgICAgZWNobyAiICAgYikgJG9iIgogICAgICAgIGVjaG8gIiAgIGMpICRvYyIKICAgICAgICBlY2hvICIgICBkKSAkb2QiCiAgICAgICAgcmVhZCAtciAtcCAiVHUgcmVzcHVlc3RhOiAiIHJlc3AKICAgICAgICByZXNwPSQoZWNobyAiJHJlc3AiIHwgdHIgLWQgJ1s6c3BhY2U6XScgfCB0ciAnQUJDRCcgJ2FiY2QnKQogICAgICAgIGlmIFtbICEgIiRyZXNwIiA9fiBeW2FiY2RdJCBdXTsgdGhlbgogICAgICAgICAgICBlY2hvIC1lICIke0F9RXNjcmliZSBzb2xvIHVuYSBsZXRyYTogYSwgYiwgYyBvIGQuJHtOfVxuIjsgY29udGludWUKICAgICAgICBmaQogICAgICAgIGlmIFsgIiQoaGFzaCAiZXNjYXBlLSR7UkVUT30tJHtufS0ke3Jlc3B9IikiID0gIiR7SEFTSEVTWyRpXX0iIF07IHRoZW4KICAgICAgICAgICAgZWNobyAtZSAiJHtWfeKclCDCoUNvcnJlY3RvISR7Tn1cbiI7IENMQVZFPSIke0NMQVZFfSR7cmVzcH0iOyBicmVhawogICAgICAgIGVsc2UKICAgICAgICAgICAgZWNobyAtZSAiJHtSfeKcmCBJbmNvcnJlY3RvLiR7Tn0iOyBwZW5hbGl6YXI7IGVjaG8KICAgICAgICBmaQogICAgZG9uZQpkb25lCgplY2hvIC1lICIke1Z9JHtCfeKYhSDCoVJldG8gJHtSRVRPfSBzdXBlcmFkbyEgVHUgcGlzdGE6JHtOfVxuIgplY2hvICIkUFJFTUlPIiB8IG9wZW5zc2wgZW5jIC1kIC1hZXMtMjU2LWNiYyAtcGJrZGYyIC1pdGVyIDEwMDAwIC1hIC1BIFwKICAgICAtcGFzcyAicGFzczplc2NhcGUke1JFVE99JHtDTEFWRX0iIDI+L2Rldi9udWxsIFwKICB8fCBlY2hvICIoRXJyb3IgYWwgZGVzY2lmcmFyIGxhIHBpc3RhOiBhdmlzYSBhbCBwcm9mZXNvcikiCmVjaG8K'
instalar_reto reto2 'IyEvdXNyL2Jpbi9lbnYgYmFzaApSRVRPPTIKUFJFR1VOVEFTPSggJCdcMzAyXDI3N0RlIHF1XDMwM1wyNTEgcGFcMzAzXDI1NXMgZXMgb3JpZ2luYXJpYSBsYSBmbG9yIGRlIFBhc2N1YSAocG9pbnNldHRpYSk/JyAkJ1wzMDJcMjc3RW4gcXVcMzAzXDI1MSBwcm92aW5jaWEgZXN0XDMwM1wyNDEgSmlqb25hLCBmYW1vc2EgcG9yIHN1IHR1cnJcMzAzXDI2M24/JyAkJ1wzMDJcMjc3RW4gcXVcMzAzXDI1MSBjaXVkYWQgbmFjaVwzMDNcMjYzIGVsIHBvZXRhIEFudG9uaW8gTWFjaGFkbz8nICkKT1BDSU9ORVM9KCAkJ01cMzAzXDI1MXhpY298RXNwYVwzMDNcMjYxYXxOb3J1ZWdhfEl0YWxpYScgJCdWYWxlbmNpYXxNdXJjaWF8QWxpY2FudGV8QWxtZXJcMzAzXDI1NWEnIFNvcmlhXHxTZXZpbGxhXHxNYWRyaWRcfEJhZXphICkKSEFTSEVTPSggMGIyMzcxNmE3OGViYTM4MmY0YmMzNzdhY2I3NDNjZDU2NjU0OGVkOTQ2MzlhMjYyM2MwZjRkMjhiMDg3MzYzNiA2Yjc2MmRjZTFjM2MyY2I0NTA5NTYxN2YwM2FkMzRhNWU5YTQzNDI5MTNmZWIwNjRkYjEzYTJmMWE4YWE2Y2JiIDU2NWQ4MzhkYzdiMzExN2ZiODExNWU4YzYzZWZiNmUxN2YwNDYzM2MwNjA4YzE3N2ViZDEyZmM3M2Y4MDQ0MWIgKQpQUkVNSU89J1UyRnNkR1ZrWDErTkNJd2t0NlNPLytjellvK2N0L0NjNU1GTEN4TllNZjU0anhSY1pGb2k3cktpbDJiTjNKWXU1eEV3dWtMclFrekdRRi9xWHEwcFNDZFpOOStZd09pYlNPNkFzNWExNXljOURVMkxlSGtBYllLb2RNL002Q1NDQzAzQWtWZEJWMVc3NnlQWWw1MS9XU01OYmdXcDZjRHcwYlM3WEJlWFZCL01OY2hHZ1h1S3lOd3FCVVNyZThZWWkrMCtncHgxVXFLbjRNc0hSakVoWDlwM2lUblAwWkdqd0txUUlGSGY0alhqWkJvZTNzaGMzWjdrWkNTbkZsVnBmVHA1S0RHYXNKSXRSZWN0WUd2bVFGaGRMcTZIUjZwdUxER1R6b2tOV3diUFhHazY4UXZQVDJyR2ZGYnFkWEdzJwojIC0tLS0gTW90b3IgY29tw7puIGRlIGxvcyByZXRvcyAobm8gZWRpdGFyOyBsYXMgcHJlZ3VudGFzIGVzdMOhbiBlbiByZXRvcy50eHQpIC0tLS0KUEVOQUw9MTUgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICMgc2VndW5kb3MgZGUgcGVuYWxpemFjacOzbiBwb3IgZmFsbG8KQkxPUVVFTz0iL3RtcC8uZXNjYXBlX3BlbmFsX3JldG8ke1JFVE99IiAgICMgcGFyYSBxdWUgcmVsYW56YXIgbm8gc2FsdGUgbGEgcGVuYWxpemFjacOzbgoKQj0iXGVbMW0iOyBWPSJcZVszMm0iOyBSPSJcZVszMW0iOyBBPSJcZVszM20iOyBDPSJcZVszNm0iOyBOPSJcZVswbSIKCmhhc2goKSB7IHByaW50ZiAnJXMnICIkMSIgfCBzaGEyNTZzdW0gfCBjdXQgLWMxLTY0OyB9Cgplc3BlcmFyX3BlbmFsKCkgewogICAgbG9jYWwgYWhvcmEgZmluIHJlc3RvCiAgICBbIC1mICIkQkxPUVVFTyIgXSB8fCByZXR1cm4gMAogICAgZmluPSQoY2F0ICIkQkxPUVVFTyIgMj4vZGV2L251bGwpOyBhaG9yYT0kKGRhdGUgKyVzKQogICAgW1sgIiRmaW4iID1+IF5bMC05XSskIF1dIHx8IHJldHVybiAwCiAgICByZXN0bz0kKCggZmluIC0gYWhvcmEgKSkKICAgIHdoaWxlIFsgIiRyZXN0byIgLWd0IDAgXTsgZG8KICAgICAgICBwcmludGYgIlxyJHtSfeKPsyBQZW5hbGl6YWNpw7NuOiBlc3BlcmEgJTJkIHMuLi4ke059ICIgIiRyZXN0byIKICAgICAgICBzbGVlcCAxOyByZXN0bz0kKCggcmVzdG8gLSAxICkpCiAgICBkb25lCiAgICBwcmludGYgIlxyJTQwc1xyIiAiICIKICAgIHJtIC1mICIkQkxPUVVFTyIgMj4vZGV2L251bGwKfQoKcGVuYWxpemFyKCkgewogICAgZWNobyAkKCggJChkYXRlICslcykgKyBQRU5BTCApKSA+ICIkQkxPUVVFTyIgMj4vZGV2L251bGwKICAgIGVzcGVyYXJfcGVuYWwKfQoKY2xlYXIKZWNobyAtZSAiJHtDfSR7Qn3ilZTilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZDilZcke059IgpwcmludGYgICIke0N9JHtCfeKVkSUtNDZz4pWRJHtOfVxuIiAiICAgUkVUTyAke1JFVE99IC0gUGFwYSBOb2VsIHByZWd1bnRhIgplY2hvIC1lICIke0N9JHtCfeKVmuKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVnSR7Tn0iCmVjaG8gLWUgIlJlc3BvbmRlIGVzY3JpYmllbmRvICR7Qn1hJHtOfSwgJHtCfWIke059LCAke0J9YyR7Tn0gbyAke0J9ZCR7Tn0geSBwdWxzYSBJbnRyby4iCmVjaG8gLWUgIkNhZGEgZmFsbG86ICR7Un0ke1BFTkFMfSBzIGRlIHBlbmFsaXphY2nDs24ke059LlxuIgoKZXNwZXJhcl9wZW5hbApDTEFWRT0iIgpmb3IgaSBpbiAiJHshUFJFR1VOVEFTW0BdfSI7IGRvCiAgICBuPSQoKCBpICsgMSApKQogICAgSUZTPSd8JyByZWFkIC1yIG9hIG9iIG9jIG9kIDw8PCAiJHtPUENJT05FU1skaV19IgogICAgd2hpbGUgdHJ1ZTsgZG8KICAgICAgICBlY2hvIC1lICIke0J9UHJlZ3VudGEgJHtufS8keyNQUkVHVU5UQVNbQF19OiAke1BSRUdVTlRBU1skaV19JHtOfSIKICAgICAgICBlY2hvICIgICBhKSAkb2EiCiAgICAgICAgZWNobyAiICAgYikgJG9iIgogICAgICAgIGVjaG8gIiAgIGMpICRvYyIKICAgICAgICBlY2hvICIgICBkKSAkb2QiCiAgICAgICAgcmVhZCAtciAtcCAiVHUgcmVzcHVlc3RhOiAiIHJlc3AKICAgICAgICByZXNwPSQoZWNobyAiJHJlc3AiIHwgdHIgLWQgJ1s6c3BhY2U6XScgfCB0ciAnQUJDRCcgJ2FiY2QnKQogICAgICAgIGlmIFtbICEgIiRyZXNwIiA9fiBeW2FiY2RdJCBdXTsgdGhlbgogICAgICAgICAgICBlY2hvIC1lICIke0F9RXNjcmliZSBzb2xvIHVuYSBsZXRyYTogYSwgYiwgYyBvIGQuJHtOfVxuIjsgY29udGludWUKICAgICAgICBmaQogICAgICAgIGlmIFsgIiQoaGFzaCAiZXNjYXBlLSR7UkVUT30tJHtufS0ke3Jlc3B9IikiID0gIiR7SEFTSEVTWyRpXX0iIF07IHRoZW4KICAgICAgICAgICAgZWNobyAtZSAiJHtWfeKclCDCoUNvcnJlY3RvISR7Tn1cbiI7IENMQVZFPSIke0NMQVZFfSR7cmVzcH0iOyBicmVhawogICAgICAgIGVsc2UKICAgICAgICAgICAgZWNobyAtZSAiJHtSfeKcmCBJbmNvcnJlY3RvLiR7Tn0iOyBwZW5hbGl6YXI7IGVjaG8KICAgICAgICBmaQogICAgZG9uZQpkb25lCgplY2hvIC1lICIke1Z9JHtCfeKYhSDCoVJldG8gJHtSRVRPfSBzdXBlcmFkbyEgVHUgcGlzdGE6JHtOfVxuIgplY2hvICIkUFJFTUlPIiB8IG9wZW5zc2wgZW5jIC1kIC1hZXMtMjU2LWNiYyAtcGJrZGYyIC1pdGVyIDEwMDAwIC1hIC1BIFwKICAgICAtcGFzcyAicGFzczplc2NhcGUke1JFVE99JHtDTEFWRX0iIDI+L2Rldi9udWxsIFwKICB8fCBlY2hvICIoRXJyb3IgYWwgZGVzY2lmcmFyIGxhIHBpc3RhOiBhdmlzYSBhbCBwcm9mZXNvcikiCmVjaG8K'
instalar_reto reto3 'IyEvdXNyL2Jpbi9lbnYgYmFzaApSRVRPPTMKUFJFR1VOVEFTPSggJCdcMzAyXDI3N1F1XDMwM1wyNTEgZFwzMDNcMjU1YSBzZSBjZWxlYnJhIGVuIEVzcGFcMzAzXDI2MWEgbGEgZmllc3RhIGRlIGxvcyBSZXllcyBNYWdvcz8nICQnXDMwMlwyNzdDdVwzMDNcMjQxbCBlcyBlbCBwbGFuZXRhIG1cMzAzXDI0MXMgZ3JhbmRlIGRlbCBzaXN0ZW1hIHNvbGFyPycgJCdcMzAyXDI3N1F1aVwzMDNcMjUxbiBjcmVcMzAzXDI2MyBlbCBuXDMwM1wyNzJjbGVvIExpbnV4IGVuIDE5OTE/JyApCk9QQ0lPTkVTPSggNlwgZGVcIGVuZXJvXHwxXCBkZVwgZW5lcm9cfDI1XCBkZVwgZGljaWVtYnJlXHwyOFwgZGVcIGRpY2llbWJyZSAkJ1NhdHVybm98TmVwdHVub3xMYSBUaWVycmF8SlwzMDNcMjcycGl0ZXInIEJpbGxcIEdhdGVzXHxTdGV2ZVwgSm9ic1x8TGludXNcIFRvcnZhbGRzXHxSaWNoYXJkXCBTdGFsbG1hbiApCkhBU0hFUz0oIDk4ZjBjYTBjYjRkMjQxZWIxYTIwOTNhMGEzYTJjZjJkOTZiMTc3OTY2ZTQ0ZjQ0ODlkMDA1NDFmMTdiNzY2MDEgODc3ZWY3ODU2OTU5MGVmNmQ4NWQ0NDk5YmE1NTFmZDg3ZjI1Y2ExNGNhNGVjNTFjNjBmODMwYTExN2QyNWM0NyAwMTlmYjJhZDMzNzZhOThhZDM4MWFiZjU1YTAwYzcxY2RjNTM1ZWZjMGZmZWNmOGVkOWU1NjkwZjkyZDQ4MzNjICkKUFJFTUlPPSdVMkZzZEdWa1gxL25BajRCSk03YTFGUVNsZ2UyMkIwNFhtRDdSY2tVSm1oQ2NhZDE5RFh5WGNiR0l2Sjk5OVRmUittOU45UDNpMWFWalJEN3ZBY2hxbWxwMFJmd203cU1LNTE5MlY1QnM1YUhZQ1orWXNZZGs4NzdyY09aeGpHczBOK3NiVzk5MlUvcXc3SFQ4Sml5U3gwWjBlWVZOK3ZxNlE1d2IyUWZMR0VsTDJjRHhyY0RXQ2pTWVVDUWlIcHRtaGVHWlMyWUtKcTNoMDNJb2NvVTNSQVVVeDFObzJ3cjZmamZzOEhiTkNNWEgrbURwVHc1UFBDSER3dWlFdzBsVXJudzJjdHF5ZzlJWm9ZanhJaWNOajdCWjhvcjFMWE9YbURoM1ljaDZxaz0nCiMgLS0tLSBNb3RvciBjb23Dum4gZGUgbG9zIHJldG9zIChubyBlZGl0YXI7IGxhcyBwcmVndW50YXMgZXN0w6FuIGVuIHJldG9zLnR4dCkgLS0tLQpQRU5BTD0xNSAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgIyBzZWd1bmRvcyBkZSBwZW5hbGl6YWNpw7NuIHBvciBmYWxsbwpCTE9RVUVPPSIvdG1wLy5lc2NhcGVfcGVuYWxfcmV0byR7UkVUT30iICAgIyBwYXJhIHF1ZSByZWxhbnphciBubyBzYWx0ZSBsYSBwZW5hbGl6YWNpw7NuCgpCPSJcZVsxbSI7IFY9IlxlWzMybSI7IFI9IlxlWzMxbSI7IEE9IlxlWzMzbSI7IEM9IlxlWzM2bSI7IE49IlxlWzBtIgoKaGFzaCgpIHsgcHJpbnRmICclcycgIiQxIiB8IHNoYTI1NnN1bSB8IGN1dCAtYzEtNjQ7IH0KCmVzcGVyYXJfcGVuYWwoKSB7CiAgICBsb2NhbCBhaG9yYSBmaW4gcmVzdG8KICAgIFsgLWYgIiRCTE9RVUVPIiBdIHx8IHJldHVybiAwCiAgICBmaW49JChjYXQgIiRCTE9RVUVPIiAyPi9kZXYvbnVsbCk7IGFob3JhPSQoZGF0ZSArJXMpCiAgICBbWyAiJGZpbiIgPX4gXlswLTldKyQgXV0gfHwgcmV0dXJuIDAKICAgIHJlc3RvPSQoKCBmaW4gLSBhaG9yYSApKQogICAgd2hpbGUgWyAiJHJlc3RvIiAtZ3QgMCBdOyBkbwogICAgICAgIHByaW50ZiAiXHIke1J94o+zIFBlbmFsaXphY2nDs246IGVzcGVyYSAlMmQgcy4uLiR7Tn0gIiAiJHJlc3RvIgogICAgICAgIHNsZWVwIDE7IHJlc3RvPSQoKCByZXN0byAtIDEgKSkKICAgIGRvbmUKICAgIHByaW50ZiAiXHIlNDBzXHIiICIgIgogICAgcm0gLWYgIiRCTE9RVUVPIiAyPi9kZXYvbnVsbAp9CgpwZW5hbGl6YXIoKSB7CiAgICBlY2hvICQoKCAkKGRhdGUgKyVzKSArIFBFTkFMICkpID4gIiRCTE9RVUVPIiAyPi9kZXYvbnVsbAogICAgZXNwZXJhcl9wZW5hbAp9CgpjbGVhcgplY2hvIC1lICIke0N9JHtCfeKVlOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVkOKVlyR7Tn0iCnByaW50ZiAgIiR7Q30ke0J94pWRJS00NnPilZEke059XG4iICIgICBSRVRPICR7UkVUT30gLSBQYXBhIE5vZWwgcHJlZ3VudGEiCmVjaG8gLWUgIiR7Q30ke0J94pWa4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWQ4pWdJHtOfSIKZWNobyAtZSAiUmVzcG9uZGUgZXNjcmliaWVuZG8gJHtCfWEke059LCAke0J9YiR7Tn0sICR7Qn1jJHtOfSBvICR7Qn1kJHtOfSB5IHB1bHNhIEludHJvLiIKZWNobyAtZSAiQ2FkYSBmYWxsbzogJHtSfSR7UEVOQUx9IHMgZGUgcGVuYWxpemFjacOzbiR7Tn0uXG4iCgplc3BlcmFyX3BlbmFsCkNMQVZFPSIiCmZvciBpIGluICIkeyFQUkVHVU5UQVNbQF19IjsgZG8KICAgIG49JCgoIGkgKyAxICkpCiAgICBJRlM9J3wnIHJlYWQgLXIgb2Egb2Igb2Mgb2QgPDw8ICIke09QQ0lPTkVTWyRpXX0iCiAgICB3aGlsZSB0cnVlOyBkbwogICAgICAgIGVjaG8gLWUgIiR7Qn1QcmVndW50YSAke259LyR7I1BSRUdVTlRBU1tAXX06ICR7UFJFR1VOVEFTWyRpXX0ke059IgogICAgICAgIGVjaG8gIiAgIGEpICRvYSIKICAgICAgICBlY2hvICIgICBiKSAkb2IiCiAgICAgICAgZWNobyAiICAgYykgJG9jIgogICAgICAgIGVjaG8gIiAgIGQpICRvZCIKICAgICAgICByZWFkIC1yIC1wICJUdSByZXNwdWVzdGE6ICIgcmVzcAogICAgICAgIHJlc3A9JChlY2hvICIkcmVzcCIgfCB0ciAtZCAnWzpzcGFjZTpdJyB8IHRyICdBQkNEJyAnYWJjZCcpCiAgICAgICAgaWYgW1sgISAiJHJlc3AiID1+IF5bYWJjZF0kIF1dOyB0aGVuCiAgICAgICAgICAgIGVjaG8gLWUgIiR7QX1Fc2NyaWJlIHNvbG8gdW5hIGxldHJhOiBhLCBiLCBjIG8gZC4ke059XG4iOyBjb250aW51ZQogICAgICAgIGZpCiAgICAgICAgaWYgWyAiJChoYXNoICJlc2NhcGUtJHtSRVRPfS0ke259LSR7cmVzcH0iKSIgPSAiJHtIQVNIRVNbJGldfSIgXTsgdGhlbgogICAgICAgICAgICBlY2hvIC1lICIke1Z94pyUIMKhQ29ycmVjdG8hJHtOfVxuIjsgQ0xBVkU9IiR7Q0xBVkV9JHtyZXNwfSI7IGJyZWFrCiAgICAgICAgZWxzZQogICAgICAgICAgICBlY2hvIC1lICIke1J94pyYIEluY29ycmVjdG8uJHtOfSI7IHBlbmFsaXphcjsgZWNobwogICAgICAgIGZpCiAgICBkb25lCmRvbmUKCmVjaG8gLWUgIiR7Vn0ke0J94piFIMKhUmV0byAke1JFVE99IHN1cGVyYWRvISBUdSBwaXN0YToke059XG4iCmVjaG8gIiRQUkVNSU8iIHwgb3BlbnNzbCBlbmMgLWQgLWFlcy0yNTYtY2JjIC1wYmtkZjIgLWl0ZXIgMTAwMDAgLWEgLUEgXAogICAgIC1wYXNzICJwYXNzOmVzY2FwZSR7UkVUT30ke0NMQVZFfSIgMj4vZGV2L251bGwgXAogIHx8IGVjaG8gIihFcnJvciBhbCBkZXNjaWZyYXIgbGEgcGlzdGE6IGF2aXNhIGFsIHByb2Zlc29yKSIKZWNobwo='

# ==================================================================
#  COMANDO FINAL: salvar_navidad
# ==================================================================
cat > "$BIN/salvar_navidad" <<'FINAL'
#!/usr/bin/env bash
LIB=/var/lib/escape; BLOQ=/tmp/.escape_penal_final; PENAL=20
V="\e[32m"; R="\e[31m"; A="\e[33m"; B="\e[1m"; N="\e[0m"
espera() {
    [ -f "$BLOQ" ] || return 0
    local r=$(( $(cat "$BLOQ" 2>/dev/null || echo 0) - $(date +%s) ))
    while [ "$r" -gt 0 ]; do printf "\r${R}⏳ El trineo se ha calado: espera %2d s${N} " "$r"; sleep 1; r=$((r-1)); done
    printf "\r%45s\r" " "; rm -f "$BLOQ" 2>/dev/null
}
espera
echo -e "${B}🛷 Servidor del trineo · introduce el código de arranque${N}"
read -r -p "Código de 6 cifras: " cod
cod=$(echo "$cod" | tr -d '[:space:]')
if [ "$(printf '%s' "escape-final-${cod}" | sha256sum | cut -c1-64)" = "$(cat $LIB/codigo.sha256)" ]; then
    seg=$(( $(date +%s) - $(cat $LIB/inicio) ))
    echo -e "${V}${B}"
    echo "                          *"
    echo "                         /^\\"
    echo "                        /o  \\        ¡¡ NAVIDAD SALVADA !!"
    echo "                       /  *  \\"
    echo "                      / o   o \\      El trineo ha despegado"
    echo "                     /   *     \\     y los regalos llegarán a tiempo."
    echo "                    /o    o   * \\"
    echo "                   /_____________\\"
    echo "                         |_|"
    echo -e "${N}"
    printf "  ⏱  Tiempo: %d min %02d s   ·   Equipo: %s   ·   %s\n\n" $((seg/60)) $((seg%60)) "$(hostname)" "$(date '+%H:%M:%S')"
    echo -e "  ${A}👉 Levanta la mano y enséñale esta pantalla al profesor.${N}"
else
    echo -e "${R}✘ Código incorrecto: el trineo no arranca. Revisa el orden de los cascabeles.${N}"
    echo $(( $(date +%s) + PENAL )) > "$BLOQ" 2>/dev/null; espera
fi
FINAL
chmod 755 "$BIN/salvar_navidad"

# ==================================================================
clear 2>/dev/null
echo "================================================================"
echo "  🎄 Servidor del Polo Norte preparado. ¡Que empiece la misión!"
echo "================================================================"
echo "  Lee las instrucciones con:   cat ~/LEEME_NAVIDAD.txt"
echo "================================================================"
