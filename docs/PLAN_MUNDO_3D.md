# VIDA LIBRE: CUBA — plan técnico del mundo 3D

## Objetivo
Convertir la primera demo web en un simulador de vida cubana en 3D, jugable desde Android y con partidas persistentes. La demo actual de botones y estadísticas no se considera el juego final.

## Reglas de producto ya acordadas
- Ambientación contemporánea en Cuba; comenzar a los 18 años.
- Mundo abierto con barrios, viviendas, calles, comercios, bodegas y vehículos.
- El jugador debe ver al personaje desplazarse y ejecutar acciones; no basta con pulsar una opción y recibir un texto.
- Trabajos estatales y mipymes, economía en CUP y vida cotidiana cubana.
- Apagones variables; el estado eléctrico afecta el mundo.
- El tiempo del juego avanza aceleradamente: una jornada laboral de 8 horas se representa en unos 5 minutos reales.
- Envejecimiento, salud, accidentes y continuidad de la historia con un hijo cuando corresponda.
- Guardado de la partida en la nube y controles táctiles pensados para Android.

## Etapas de desarrollo

### Etapa 1 — Base 3D y control del jugador
- Integrar un motor 3D web compatible con Android.
- Crear una escena exterior inicial inspirada en una calle habanera: asfalto, aceras, edificios, vegetación y luz natural.
- Incorporar cámara en tercera persona y controles táctiles de movimiento/cámara.
- Preparar el sistema de carga de modelos 3D para que el personaje y los vehículos puedan sustituirse por modelos realistas.
- Mantener el guardado de usuario y personaje existente.

### Etapa 2 — Personaje y animaciones
- Modelo humano realista con animaciones de caminar, correr, estar quieto, sentarse y trabajar.
- Colisiones, gravedad, navegación y cámara que siga al personaje.
- Interacciones contextuales con puertas, comercios, objetos y vehículos.

### Etapa 3 — Primer barrio jugable
- Construir una zona pequeña y continua antes de intentar representar toda Cuba.
- Añadir una vivienda inicial, una bodega, una parada, una calle principal y puntos de interés.
- Añadir tráfico y peatones con comportamiento básico.

### Etapa 4 — Sistemas de vida
- Trabajo, salario, horarios, energía, salud, comida, dinero y vivienda.
- Diferenciar empleos estatales y mipymes.
- Apagones y servicios que cambian según el estado del mundo.
- Persistir el estado del mundo y la ubicación del personaje.

### Etapa 5 — Multijugador, economía y acceso
- Diseñar sincronización multijugador y protección contra trampas.
- Implementar prueba de 2 días y suscripción solo después de validar el juego.
- Investigar una pasarela de pago legal y técnicamente disponible para jugadores en Cuba. No cobrar ni guardar datos de tarjetas directamente en el juego.

## Criterios para considerar jugable la primera demo 3D
1. El jugador puede entrar desde Android.
2. Ve un entorno 3D, no una ilustración estática.
3. Puede mover al personaje con controles táctiles y observarlo desde una cámara en tercera persona.
4. El personaje y la escena mantienen una tasa de cuadros estable en teléfonos modestos.
5. La partida se guarda y se puede reanudar.

## Estado honesto
La rama actual contiene la primera interfaz web y la lógica inicial de cuentas/partidas. Todavía no contiene el mundo 3D, modelos humanos realistas, multijugador ni pagos. Esta hoja de ruta no afirma que esas funciones estén implementadas.
