# Sound Co-Pilot Pi Edition

Actualizaciones de la app para Raspberry Pi 4 (Raspberry Pi OS Bookworm de 64 bits).

## Instalar

En la terminal de la Raspberry Pi:

```bash
curl -fsSL https://raw.githubusercontent.com/omarp4304-cyber/sound-co-pilot-updates/main/pi/instalar.sh | bash
```

Opciones (despues de `bash -s --`): `--dir <ruta>`, `--sin-extras`, `--sin-modelos`, `--simular`.

## Archivos de esta carpeta

- `instalar.sh`: instalador de un paso. Si ya hay una instalacion, la actualiza conservando los datos.
- `updates.json`: manifiesto que lee la Pi para saber si hay version nueva. Es independiente del
  `updates.json` de la raiz, que es solo de la app de PC.

Los paquetes viven en los releases con etiqueta `pi-vX.Y.Z`.
