# CDU Check

[English](../../README.md) · [Deutsch](../de/README.md) · [Français](../fr/README.md) · **Español** · [Svenska](../sv/README.md) · [Suomi](../fi/README.md) · [Deutsch (Schweiz)](../de-CH/README.md) · [Afrikaans](../af/README.md)

CDU Check es un mod de diagnóstico de refrigeración de solo lectura para DataCenter Tycoon, creado por JCoNet LTD. Su objetivo es que se pueda seguir el circuito de cada rack, desde una instalación inicial por aire hasta una planta de agua con varias ramas. Si algo deja de funcionar, la página Cooling debe indicar qué racks están afectados y en qué etapa se puede confirmar el primer fallo.

[Versiones experimentales](https://github.com/jcodog/dct-cdu-check/releases) | [Qué queremos construir](design.md) | [Guía de uso y ajustes](player-guide.md) | [Hoja de ruta y comprobaciones](roadmap.md) | [Guía de mantenimiento](releases.md)

## Estado

| Área | Estado |
| --- | --- |
| Página Cooling en Company > Systems e informe con Ctrl+F4 | Implementados en la versión experimental |
| Agrupación por línea de suministro, etapas y racks desplegables, desagüe solo cuando corresponde | Implementados y cubiertos por pruebas con datos de ejemplo. Falta comprobarlos en instalaciones iniciales y refrigeradas por agua dentro del juego |
| Estados, totales de racks y atribución de fallos | Implementados donde el juego expone los datos. No se ha demostrado la cobertura completa del rack a la red principal ni la recuperación de fallos en juego |
| Correcciones de selección lateral, título y actualización | Implementadas. Falta comprobar el aspecto en juego y la fluidez en partidas grandes |
| Anfitrión, invitado y versión estable | Sin aprobación. El moderador probó la versión 0.4.0, no la actual |

Ambos proyectos son experimentales. Un ZIP publicado y unas pruebas automatizadas aprobadas no demuestran el funcionamiento en juego, el rendimiento ni el multijugador. Publicar en GitHub no equivale a obtener la aprobación del catálogo de DCT Launcher.
