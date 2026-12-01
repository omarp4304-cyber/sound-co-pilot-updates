#!/usr/bin/env bash
set -euo pipefail
# Todo va dentro de main(): con "curl ... | bash" bash lee el script desde stdin y, sin esto,
# cualquier comando que lea stdin se comeria el resto del instalador.
main() {
BASE_URL="https://raw.githubusercontent.com/omarp4304-cyber/sound-co-pilot-updates/main/pi/updates.json"
DIR="$HOME/sound-copilot"; PESOS="${SCP_PI_PESOS:-$HOME/scp-pesos}"
EXTRAS=1; MODELOS=1; SIMULAR=0; MANIFIESTO="${SCP_PI_MANIFIESTO_URL:-$BASE_URL}"
while (($#)); do
    case "$1" in
        --dir) DIR="$2"; shift 2;; --sin-extras) EXTRAS=0; shift;; --sin-modelos) MODELOS=0; shift;;
        --manifiesto) MANIFIESTO="$2"; shift 2;; --simular) SIMULAR=1; shift;;
        *) echo "Opcion desconocida: $1" >&2; exit 2;;
    esac
done
DIR="$(realpath -m "$DIR")"
PESOS="$(realpath -ms "$PESOS")"  # -s: conserva enlaces como ~/scp-pesos
# systemd no acepta comillas en WorkingDirectory: las rutas no pueden llevar espacios.
if [[ "$DIR" == *[[:space:]]* || "$PESOS" == *[[:space:]]* ]]; then
    echo "La carpeta de instalacion y la de pesos no pueden tener espacios: $DIR / $PESOS" >&2; exit 2
fi
TMP="$(mktemp -d)"; trap 'rm -rf "$TMP"' EXIT

leer_url() {
    python3 - "$1" "$MANIFIESTO" <<'PY'
import sys,urllib.parse,urllib.request
url,manifest=sys.argv[1:]; target=urllib.parse.urlparse(url); origin=urllib.parse.urlparse(manifest)
allowed={'github.com','objects.githubusercontent.com','raw.githubusercontent.com','release-assets.githubusercontent.com'}
if origin.scheme in ('http','file'):
 if target.scheme!=origin.scheme or target.netloc!=origin.netloc: raise SystemExit('URL fuera del origen de pruebas.')
elif target.scheme!='https' or (target.hostname or '').lower() not in allowed:
 raise SystemExit('URL de descarga no permitida.')
with urllib.request.urlopen(url,timeout=30) as response:
 final=urllib.parse.urlparse(response.geturl())
 if origin.scheme in ('http','file'):
  if final.scheme!=origin.scheme or final.netloc!=origin.netloc: raise SystemExit('Redireccion fuera del origen de pruebas.')
 elif final.scheme!='https' or (final.hostname or '').lower() not in allowed:
  raise SystemExit('Redireccion a un host no permitido.')
 sys.stdout.buffer.write(response.read())
PY
}
echo "Sound Co-Pilot Pi Edition: comprobando Raspberry Pi OS..."
[[ "$(uname -m)" == "aarch64" ]] || { echo "Se requiere arquitectura aarch64 (64 bits)." >&2; exit 1; }
grep -q '^VERSION_CODENAME=bookworm$' /etc/os-release || { echo "Se requiere Raspberry Pi OS Bookworm." >&2; exit 1; }
ESPACIO_RUTA="$(dirname "$DIR")"
while [[ ! -e "$ESPACIO_RUTA" ]]; do ESPACIO_RUTA="$(dirname "$ESPACIO_RUTA")"; done
LIBRES_KB="$(df -Pk "$ESPACIO_RUTA" | awk 'NR==2 {print $4}')"
LIBRES_GB=$((LIBRES_KB / 1024 / 1024))
(( LIBRES_GB >= 3 )) || echo "Aviso: hay menos de 3 GB libres (${LIBRES_GB} GB)."
MANIFEST_FILE="$TMP/updates.json"; leer_url "$MANIFIESTO" > "$MANIFEST_FILE"
python3 - "$MANIFEST_FILE" "$MANIFIESTO" <<'PY'
import json,pathlib,sys
from urllib.parse import urlparse
m=json.load(open(sys.argv[1],encoding='utf-8'))
assert m.get('schema_version') == 1 and m.get('edicion') == 'Sound Co-Pilot Pi Edition'
assert m.get('release_tag') == 'pi-v'+m['latest_version']
origin=urlparse(sys.argv[2]); allowed={'github.com','objects.githubusercontent.com','raw.githubusercontent.com','release-assets.githubusercontent.com'}
for k in ('paquete','modelos'):
 x=m[k]
 if k=='modelos' and x.get('disponible') is False: continue
 assert x['nombre'] and int(x['bytes'])>0 and len(x['sha256'])==64
 u=urlparse(x['url'])
 if origin.scheme in ('http','file'): assert u.scheme==origin.scheme and u.netloc==origin.netloc, 'En pruebas, asset debe compartir origen con manifiesto: '+x['url']
 else: assert u.scheme=='https' and (u.hostname or '').lower() in allowed, 'URL de descarga no permitida: '+x['url']
 assert pathlib.PurePosixPath(x['nombre']).name==x['nombre'] and x['nombre'] not in ('.','..'), 'Nombre de asset invalido.'
print('Manifiesto valido: Pi Edition v'+m['latest_version'])
PY
obtener() { python3 - "$1" "$2" "$3" <<'PY'
import json,sys
x=json.load(open(sys.argv[1],encoding='utf-8'))[sys.argv[2]]
print(x.get(sys.argv[3],''))
PY
}
PAQ_NOMBRE="$(obtener "$MANIFEST_FILE" paquete nombre)"; PAQ_URL="$(obtener "$MANIFEST_FILE" paquete url)"
PAQ_SHA="$(obtener "$MANIFEST_FILE" paquete sha256)"; PAQ_BYTES="$(obtener "$MANIFEST_FILE" paquete bytes)"
PAQUETE="$TMP/$PAQ_NOMBRE"
echo "Descargando y verificando $PAQ_NOMBRE..."
leer_url "$PAQ_URL" > "$PAQUETE"
[[ "$(wc -c < "$PAQUETE" | tr -d ' ')" == "$PAQ_BYTES" ]] || { echo "Tamano del paquete incorrecto." >&2; exit 1; }
echo "$PAQ_SHA  $PAQUETE" | sha256sum -c - >/dev/null

# El tar se valida manualmente: el Python 3.11.2 de Bookworm no trae filter=data.
python3 - "$PAQUETE" "$TMP/codigo" <<'PY'
import pathlib,sys,tarfile
out=pathlib.Path(sys.argv[2]); out.mkdir()
with tarfile.open(sys.argv[1],'r:gz') as t:
 ms=t.getmembers()
 files=set()
 for m in ms:
  p=pathlib.PurePosixPath(m.name.rstrip('/'))
  if p.is_absolute() or not p.parts or any(x in ('..','.','') for x in p.parts) or '\\' in m.name: raise SystemExit('Ruta insegura en el paquete: '+m.name)
  s=p.as_posix()
  protegida=(s.startswith(('data/','.venv/','logs/','DJRAM/voices/','_update_backups/','_updates_pending/','RAW Audio/','temp_runtime/')) or any(x.endswith(' RESULT') for x in p.parts) or (s.startswith('Assets/') and not s.startswith('Assets/branding/')))
  if protegida: raise SystemExit('Ruta protegida dentro del paquete: '+m.name)
  if not (m.isfile() or m.isdir()): raise SystemExit('Enlaces y dispositivos no permitidos: '+m.name)
  if m.isfile(): files.add(m.name)
 for m in ms:
  p=out.joinpath(*pathlib.PurePosixPath(m.name.rstrip('/')).parts)
  if m.isdir(): p.mkdir(parents=True,exist_ok=True); continue
  p.parent.mkdir(parents=True,exist_ok=True)
  with t.extractfile(m) as src, p.open('wb') as dst: dst.write(src.read())
listed={x.strip() for x in (out/'pi/MANIFIESTO_ARCHIVOS.txt').read_text(encoding='utf-8').splitlines() if x.strip() and not x.lstrip().startswith('#')}
if not listed.issubset(files): raise SystemExit('El manifiesto de archivos no coincide con el paquete.')
PY
if (( SIMULAR )); then
    DISPONIBLE="$(obtener "$MANIFEST_FILE" modelos disponible)"
    if (( MODELOS )) && [[ "$DISPONIBLE" != "False" && "$DISPONIBLE" != "false" ]]; then
        MOD_NOMBRE="$(obtener "$MANIFEST_FILE" modelos nombre)"; MOD_URL="$(obtener "$MANIFEST_FILE" modelos url)"
        MOD_SHA="$(obtener "$MANIFEST_FILE" modelos sha256)"; MOD_BYTES="$(obtener "$MANIFEST_FILE" modelos bytes)"
        MOD_TAR="$TMP/$MOD_NOMBRE"
        leer_url "$MOD_URL" > "$MOD_TAR"
        [[ "$(wc -c < "$MOD_TAR" | tr -d ' ')" == "$MOD_BYTES" ]] || { echo "Tamano del paquete de modelos incorrecto." >&2; exit 1; }
        echo "$MOD_SHA  $MOD_TAR" | sha256sum -c - >/dev/null
        python3 - "$MOD_TAR" <<'PY'
import pathlib,sys,tarfile
with tarfile.open(sys.argv[1],'r:gz') as t:
 for m in t.getmembers():
  p=pathlib.PurePosixPath(m.name)
  if p.is_absolute() or any(x in ('..','.','') for x in p.parts) or not m.isfile() or len(p.parts)!=1: raise SystemExit('Archivo de modelo inesperado: '+m.name)
PY
    fi
    echo "Simulacion: paquete y checksum correctos. Se instalaria en $DIR; pesos en $PESOS."
    echo "Extras: $EXTRAS; modelos: $MODELOS; servicio systemd y acceso de escritorio: si."
    exit 0
fi
if [[ -d "$DIR" && -f "$DIR/backend/app.py" ]]; then
    echo "Instalacion existente detectada; aplicando paquete con el actualizador reversible..."
    SCP_PI_ROOT="$DIR" SCP_PI_MANIFIESTO_URL="$MANIFIESTO" PYTHONPATH="$TMP/codigo/backend" python3 - "$PAQUETE" <<'PY'
import sys
from actualizador_pi import aplicar
aplicar(paquete=sys.argv[1],manifiesto_url=None)
PY
else
    mkdir -p "$DIR"
    cp -a "$TMP/codigo/." "$DIR/"
    mkdir -p "$DIR/data"
    while IFS= read -r -d '' plantilla; do
        nombre="$(basename "$plantilla")"
        [[ -e "$DIR/data/$nombre" ]] || cp "$plantilla" "$DIR/data/$nombre"
    done < <(find "$DIR/pi/data_inicial" -type f -name '*.json' -print0)
    (cd "$DIR" && bash pi/instalar_pi.sh)
fi
if (( EXTRAS )); then (cd "$DIR" && bash pi/instalar_extras_pi.sh); fi
if (( MODELOS )); then
    DISPONIBLE="$(obtener "$MANIFEST_FILE" modelos disponible)"
    if [[ "$DISPONIBLE" == "False" || "$DISPONIBLE" == "false" ]]; then echo "El manifiesto no publica modelos ONNX; se conservan los pesos existentes."; MODELOS=0; fi
fi
if (( MODELOS )); then
    MOD_NOMBRE="$(obtener "$MANIFEST_FILE" modelos nombre)"; MOD_URL="$(obtener "$MANIFEST_FILE" modelos url)"
    MOD_SHA="$(obtener "$MANIFEST_FILE" modelos sha256)"; MOD_BYTES="$(obtener "$MANIFEST_FILE" modelos bytes)"
    MOD_TAR="$TMP/$MOD_NOMBRE"; mkdir -p "$PESOS"
    HAY_MODELOS=1
    for modelo in ligero ligeromas seis; do
        [[ -s "$PESOS/htdemucs_${modelo}_int8.onnx" && -s "$PESOS/htdemucs_${modelo}.json" ]] || HAY_MODELOS=0
    done
    if (( ! HAY_MODELOS )); then
        leer_url "$MOD_URL" > "$MOD_TAR"
        [[ "$(wc -c < "$MOD_TAR" | tr -d ' ')" == "$MOD_BYTES" ]] || { echo "Tamano del paquete de modelos incorrecto." >&2; exit 1; }
        echo "$MOD_SHA  $MOD_TAR" | sha256sum -c - >/dev/null
        python3 - "$MOD_TAR" "$PESOS" <<'PY'
import pathlib,sys,tarfile
out=pathlib.Path(sys.argv[2])
with tarfile.open(sys.argv[1],'r:gz') as t:
 for m in t.getmembers():
  p=pathlib.PurePosixPath(m.name)
  if p.is_absolute() or any(x in ('..','.','') for x in p.parts) or not m.isfile() or len(p.parts)!=1: raise SystemExit('Archivo de modelo inesperado: '+m.name)
  with t.extractfile(m) as src, (out/p.name).open('wb') as dst: dst.write(src.read())
PY
    fi
fi
USUARIO="$(id -un)"; ROOT="$DIR"; HOME_REAL="$HOME"
python3 - "$DIR/pi/sound-copilot.service" "$USUARIO" "$ROOT" "$PESOS" > "$TMP/sound-copilot.service" <<'PY'
import pathlib,sys
texto=pathlib.Path(sys.argv[1]).read_text(encoding='utf-8')
for clave,valor in zip(('@USUARIO@','@RAIZ@','@PESOS@'),sys.argv[2:]): texto=texto.replace(clave,valor)
sys.stdout.write(texto)
PY
sudo tee /etc/systemd/system/sound-copilot.service < "$TMP/sound-copilot.service" >/dev/null
# restart (no "enable --now"): si el servicio ya corria, debe levantar el codigo nuevo.
sudo systemctl daemon-reload; sudo systemctl enable sound-copilot; sudo systemctl restart sound-copilot
mkdir -p "$HOME/.local/share/applications"
python3 - "$DIR/pi/sound-copilot.desktop" "$HOME_REAL" "$ROOT" > "$HOME/.local/share/applications/sound-copilot.desktop" <<'PY'
import pathlib,sys
texto=pathlib.Path(sys.argv[1]).read_text(encoding='utf-8')
texto=texto.replace('@HOME@',sys.argv[2]).replace('@RAIZ@',sys.argv[3])
sys.stdout.write(texto)
PY
chmod 644 "$HOME/.local/share/applications/sound-copilot.desktop"
if ! PYTHONPATH="$DIR/backend" SCP_PI_ROOT="$DIR" "$DIR/.venv/bin/python" -c 'from perfil_pi import pin_configurado; raise SystemExit(0 if pin_configurado() else 1)'; then
    echo "Define el PIN de acceso en la terminal."
    "$DIR/.venv/bin/python" "$DIR/pi/definir_pin.py" </dev/tty
fi
IP="$(hostname -I | awk '{print $1}')"
echo "Instalacion terminada: http://${IP:-IP-DE-LA-PI}:5000"
}
main "$@"
