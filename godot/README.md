# VIDA LIBRE: CUBA — prototipo 3D en Godot 4

Este directorio contiene el prototipo técnico 3D del juego y la configuración para generar un APK Android de prueba. La web de GitHub Pages no ejecuta este proyecto Godot: para jugarlo se necesita abrirlo con Godot 4 y exportar una compilación compatible.

## Lo que ya está implementado en el código

- Cámara en tercera persona y movimiento del personaje.
- Joystick táctil, giro de cámara por arrastre, botón de correr e interacción táctil.
- Modelo humano provisional generado con mallas 3D, con movimiento de brazos y piernas al caminar/correr.
- Primer barrio cubano generado por código: calles, aceras, casas de colores, árboles, una bodega y vecinos que caminan por rutas.
- Casas y bodega con una distribución interior sencilla, paredes con colisión y puerta animada.
- Entrada y salida de edificios mediante el botón INTERACTUAR o la tecla E.
- Reloj acelerado: 8 horas del juego equivalen aproximadamente a 5 minutos reales.\n- Ciclo de día y noche con orientación, intensidad y color de la luz solar ajustados a la hora.
- Ciclo eléctrico acordado: 3 horas de corriente y después un apagón de duración aleatoria entre 4 y 12 horas del juego.
- Indicadores en pantalla para el día, la hora y el estado de la corriente.

## Estado y limitaciones

Este es un prototipo de blockout, no un juego terminado. La validación automática de Godot comprueba la importación de scripts y arranca la escena principal en modo headless. Los edificios, el barrio y el personaje usan geometría provisional creada por código; todavía no son modelos artísticos de calidad GTA V. La entrada/salida de los edificios es una primera interacción de prueba.

Aún faltan, entre otras cosas:
- Modelos humanos de alta calidad, ropa, caras y animaciones completas.
- Interiores detallados y variedad de edificios accesibles.
- Vehículos, tráfico, peatones con inteligencia artificial y trabajos jugables.
- Bodega con inventario y sistema de libreta.
- Familia, economía, salud, envejecimiento, muerte y continuidad con los hijos.
- Multijugador, guardado de partidas en la nube y sincronización.
- Registro, suscripción, cobro y verificación de pagos.
- Optimización, pruebas en dispositivos Android y exportación APK.

## Desarrollo desde Android\n\nGodot dispone de un editor oficial para Android. Es experimental y su interfaz no está optimizada para teléfonos, pero permite crear y ejecutar proyectos 3D. La documentación oficial describe sus requisitos y limitaciones. En versiones actuales, la app complementaria Godot Android Build Environment (GABE) permite realizar exportaciones Gradle a APK/AAB desde Android.\n\n- Editor Android: https://godotengine.org/download/android/\n- Guía oficial: https://docs.godotengine.org/en/stable/tutorials/editor/using_the_android_editor.html\n- GABE: https://godotengine.org/article/gabe-stable-release/\n\n## Cómo probarlo cuando haya acceso al editor

1. Abrir Godot 4.
2. Importar la carpeta `godot/` del repositorio.
3. Abrir `project.godot` y ejecutar la escena principal.
4. En ordenador: WASD para moverse, Shift para correr, ratón derecho para girar la cámara y E para interactuar.
5. En pantalla táctil: joystick inferior izquierdo para moverse, botón CORRER para correr, arrastrar el lado derecho para girar la cámara y el botón INTERACTUAR para entrar/salir.

No se ha ejecutado ni validado todavía en el motor Godot; hay que probar la escena y corregir cualquier error de importación o ejecución antes de considerarla jugable.
