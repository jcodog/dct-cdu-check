# Usar CDU Check

[English](../player-guide.md) · [Deutsch](../de/player-guide.md) · [Français](../fr/player-guide.md) · **Español** · [Svenska](../sv/player-guide.md) · [Suomi](../fi/player-guide.md) · [Deutsch (Schweiz)](../de-CH/player-guide.md) · [Afrikaans](../af/player-guide.md)

1. Haz una copia de seguridad de tu partida. Cierra el juego e importa el ZIP del mod desde [GitHub Releases](https://github.com/jcodog/dct-cdu-check/releases) en DCT Launcher. El manifiesto requiere DCT ModKit 0.2.1 o posterior. No uses los archivos de código fuente que genera GitHub.
2. Activa el mod, reinicia el juego y abre Tab > Company > Systems > Cooling. Selecciona una línea de suministro para ver sus etapas y racks. En circuitos largos, usa Previous y Next.
3. Pulsa Ctrl+F4 para generar un informe actualizado en el registro y, si están activados, avisos de fallos. Un campo vacío significa que no hay datos. Un cero medido se muestra como 0.0.

## Ajustes del lanzador

Selecciona el mod en My mods > Settings en DCT Launcher 0.3.0 o posterior y reinicia el juego.

| Ajuste | Valor inicial | Uso |
| --- | --- | --- |
| Show Cooling in Company | Activado | Desactívalo si solo quieres el informe con Ctrl+F4 |
| Fault notifications per scan | 3 | Usa 0 para escribir solo en el registro. Se aplica a Ctrl+F4 |
| Panel refresh interval | 1200 ms | Aumenta el intervalo para analizar con menos frecuencia mientras la página esté abierta |

Si aparece un error de carga, usa la opción de reintentar. Al informar de un fallo, incluye las versiones del mod y del juego, el tipo de partida, el clic exacto, la hora y las líneas pertinentes de `UE4SS.log`. Adjunta una imagen o un vídeo corto si el problema es de visualización o desplazamiento. No publiques volcados completos de errores ni partidas privadas.
