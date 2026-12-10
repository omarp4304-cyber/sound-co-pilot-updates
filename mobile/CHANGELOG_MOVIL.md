# Changelog - Sound Co-Pilot Lite (Android)

## 1.4.5 build 2012 (2026-12-10)

Etiqueta: `mobile-v1.4.5+2012` - emparejada con PC 3.1.3

- Interfaz nueva con el estilo de la app de PC: cabecera grande en la biblioteca, accesos rapidos, filas de canciones y mini reproductor renovados.
- Intro animada como la de la PC, ligera para telefonos de 3 GB o menos (respeta 'Quitar animaciones').
- La letra Montserrat ya viene dentro de la app: se ve bien aunque no haya internet.
- Las portadas usan menos memoria en bibliotecas largas.

## 1.4.2 build 2011 (2026-12-09)

Etiqueta: `mobile-v1.4.2+2011` - emparejada con PC 3.1.3

- Descargar musica desde el telefono: busca o pega un enlace de YouTube y la cancion llega a Tus descargas (con la PC o directo en el telefono)
- Al descargar puedes separar en stems o mejorar con M.E.A.
- Nueva seccion Procesamiento de Audio
- Los avisos ya no cortan la separacion de stems
- App mas ligera (94 MB)

## 1.3.4 build 2008 (2026-12-06)

Etiqueta: `mobile-v1.3.4+2008` - emparejada con PC 2.2.8

- Separar stems en el telefono (sin PC): el modelo de 81 MB se descarga la primera vez
- Separar stems en la PC vinculada desde el telefono
- Mejorar con M.E.A. lite en el telefono
- Recomendado 3 GB de RAM o mas para separar en el telefono

## 1.3.3 build 7 (2026-12-05)

Etiqueta: `mobile-v1.3.3+7` - emparejada con PC 2.2.8

- Audio fluido en telefonos sencillos: la cancion ya no suena lenta, grave ni entrecortada.
- El ecualizador por pista se salta cuando esta plano, sin desincronizar los stems.
- Mas margen de audio en telefonos con menos de 4 GB de RAM.
- Mover faders y la pantalla ya no traba el reproductor.

## 1.3.2 build 6 (2026-12-05)

Etiqueta: `mobile-v1.3.2+6` - emparejada con PC 2.2.8

- Mejora la fluidez al modificar volumen y mute de stems durante la reproduccion. Solo y presets siguen aplicandose de forma sincronizada a todas las voces.

## 1.3.1 build 5 (2026-12-05)

Etiqueta: `mobile-v1.3.1+5` - emparejada con PC 2.2.8

- Reduce los redibujados de pantalla durante la reproduccion para aliviar el uso de CPU y mejorar la respuesta en telefonos modestos.

## 1.3.0 build 4 (2026-11-21)

Etiqueta: `mobile-v1.3.0+4` - emparejada con PC 2.2.8

- Vincular con un toque: al pulsar Buscar mi PC, la PC muestra un aviso para permitir el acceso. El codigo de 6 digitos sigue como alternativa (requiere la app de PC 2.2.8).
- Con un telefono por Wi-Fi la conexion ya se completa (antes daba error 403 despues de encontrar la PC).
- Cada stem descargado se compara con la huella de la PC; si llega danado se descarga de nuevo.
- Una cancion borrada (en la papelera) se puede volver a descargar y regresa a Tus descargas.
- Al volver a descargar una cancion se conserva su duracion.

## 1.2.0 build 3 (2026-09-23)

Etiqueta: `mobile-v1.2.0+3` - emparejada con PC 2.2.4

- La app se actualiza sola: al abrirla avisa si hay version nueva y la descarga e instala con un boton.
- Nueve temas con vista previa: Oscuro, Claro, AMOLED y los seis de la app de PC.
- Ecualizador nuevo de 6 bandas, igual al de la PC, con grafica tactil y espectro en vivo.
- Motor de audio nuevo: el ecualizador ya no corta lo que pasa de 12 kHz y los graves se ajustan con precision.
- Ecualizador por stem: voz, bateria, bajo y otros por separado.
- DJ RAM ya distingue el sub de los graves.
- Arreglo: la app podia cerrarse sola al salir.

## 1.1.0 build 2 (2026-09-23)

Etiqueta: `mobile-v1.1.0+2` - emparejada con PC 2.2.4

- Nueve temas con vista previa: Oscuro, Claro, AMOLED y los seis de la app de PC, con opcion de seguir al telefono.
- Ecualizador nuevo de 6 bandas, igual al de la PC: grafica tactil, espectro en vivo, A/B, deshacer y presets.
- Motor de audio nuevo: el ecualizador ya no corta lo que pasa de 12 kHz y los graves se ajustan con precision.
- Ecualizador por stem: voz, bateria, bajo y otros por separado, sin desfasar los stems.
- DJ RAM mide mejor: ya distingue el sub de los graves.
- Arreglo: la app podia cerrarse sola al salir.

## 1.0.0 build 1 (2026-09-19)

Etiqueta: `mobile-v1.0.0+1` - emparejada con PC 2.2.4

Primera version con **numeracion propia**. Antes la app del telefono se
anunciaba como 2.2.4 porque copiaba el numero de la app de PC; al abrir este
canal se separaron, porque son dos programas que se publican por separado.

- Biblioteca en el almacenamiento privado de la app, con portadas y metadatos
  importados de la PC.
- Reproductor multipista sobre `flutter_soloud` con voice group: los cuatro
  stems arrancan y se reposicionan en el mismo instante. **Deriva medida: 0 ms**
  con WAV y FLAC.
- Mezcla por stem (volumen, mute, solo) y presets, que se guardan por cancion.
- La biblioteca, las playlists, la mezcla y la ultima posicion sobreviven a
  cerrar la app, reiniciar el telefono e instalar un APK nuevo encima. Solo
  desinstalar las borra.
- Salida de audio abierta con la frecuencia y el tamano de buffer **reales del
  aparato**, leidos por `AudioManager`, en vez de 44 100 / 2048 fijos.
- Interfaz adaptada de 288 a 640 dp y a escala de texto hasta 1.6, sin
  desbordes en las 11 configuraciones de pantalla probadas.
- Modo Ambiente: cliente remoto de DJ RAM corriendo en la PC.
- Sound Co-Pilot Device: monitor remoto del equipo.
- Puente manual desde la PC con `tools/pc_to_phone.py` (FLAC u Ogg).
- Arreglo: el ecualizador tumbaba el arranque. `_applyEqualizer()` llamaba
  `deactivate()` sobre un filtro que no estaba puesto, y en flutter_soloud
  3.5.4 eso lanza `SoLoudFilterNotFoundException` en vez de no hacer nada.
  Como corre al restaurar los ajustes, la app se quedaba en el splash con
  "No se pudo iniciar el motor de audio" en cualquier instalacion cuyo
  `settings.json` fuera anterior al ecualizador.
