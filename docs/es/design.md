# Qué debe hacer CDU Check

[English](../design.md) · [Deutsch](../de/design.md) · [Français](../fr/design.md) · **Español** · [Svenska](../sv/design.md) · [Suomi](../fi/design.md) · [Deutsch (Schweiz)](../de-CH/design.md) · [Afrikaans](../af/design.md)

CDU Check debe responder tres preguntas sin obligarte a seguir cada manguera a mano: qué racks comparten suministro, cuánta refrigeración necesitan y reciben, y dónde aparece el primer déficit. Debe funcionar en una sala inicial vacía, un circuito de aire pequeño y una instalación grande con equipos de agua compartidos.

## Circuitos de refrigeración

- Muestra una fila principal por línea de suministro real. Despliégala para ver ramas, equipos y racks. Por ejemplo, una planta criogénica que alimenta tres depósitos con 5, 8 y 8 racks conectados forma una sola línea con tres ramas.
- Sigue las conexiones verificadas por los terminales, colectores y equipos de tratamiento hasta la red principal cuando sea posible. Muestra una sola vez cada equipo compartido y cuenta cada rack conectado una sola vez. Separa los equipos sin conexión.
- Distingue los conductos de aire del circuito de agua de la CDU. Muestra el desagüe por separado solo si existe un desagüe o si un equipo conectado lo requiere expresamente. Una sala inicial que solo usa aire no debe mostrar filas de agua ni fallos de desagüe.

## Mediciones y fallos

Muestra la demanda, el suministro y la capacidad observados directamente, con sus unidades. Etiqueta la demanda de los racks aguas abajo como un total, no como una lectura del equipo. La presión, el caudal y la potencia de refrigeración en kW son medidas distintas. Una lectura o conexión desconocida no es un cero ni un fallo confirmado. Indica qué racks están afectados y la primera etapa donde se ha comprobado un déficit. No des por hecho que una entrada falla si otra ruta puede compensarla.

## Interfaz y alcance

Dale a Cooling su propia página en Company > Systems, con el aspecto del juego, un icono lateral, etiquetas legibles y detalles desplegables. La navegación debe ser fluida, no se deben repetir análisis con la página oculta y los datos de una partida no deben aparecer en otra. Ctrl+F4 sigue disponible para sacar un informe rápido. El mod diagnostica problemas. No cambia el cableado ni los ajustes y no aplica parches al juego.
