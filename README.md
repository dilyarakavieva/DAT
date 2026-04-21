
Aquest directori és l'arrel del projecte 'stack' de pràctiques del curs de DAT (Disseny d'Aplicacions Telemàtiques).
Conté tot el codi font i material necessari de les pràctiques descrites en la la documentació de DAT.

Contingut:
- `README.md` (aquest fitxer).
- `stack.yaml` (configuració del projecte 'stack').
- `libs/` (dependències d'altres paquets que no es troben en el repositori).
- `*/` (paquets d'aquest projecte. Hi ha un paquet per a cada pràctica).

Visiteu la [pàgina principal de la documentació de DAT](http://soft0.upc.edu/dat/index.html)

1. El objetivo es construir un Framework Web pequeño utilizando el lenguaje Haskell. Se pasa de lo más básico (manejar peticiones HTTP a mano) a lo más avanzado (usar Transformadores de Mónadas para gestionar el estado y la configuración de forma automática).

2. Los Componentes del Framework
A. WAI (Web Application Interface)
Es la biblioteca básica de Haskell que permite que tu código se comunique con el servidor web (Warp). Define qué es una Petición (Request) y una Respuesta (Response).

B. El Monad Handler
Es el "corazón" de la práctica. Su función es encapsular tres efectos necesarios en cualquier aplicación web:

Lectura (Reader): Para acceder a los datos del Request (la URL, el método, las cabeceras).

Estado (State): Para mantener información que cambia (la sesión del usuario, puntuaciones, etc.).

Entrada/Salida (IO): Para que el servidor pueda imprimir en consola o consultar bases de datos.


3. Evolución de la Implementación (Las 3 Versiones)
La práctica te pide implementar el Handler de tres formas distintas para que veas cómo evoluciona el código:

Handler Manual: Defines el tipo como una función Request -> State -> IO (a, State). Tienes que programar tú mismo cómo se pasa el estado de una función a otra.

Handler_T1 (Alias): Usas "piezas de Lego". Defines el Handler como un alias de ReaderT sobre StateT. Ya no programas la lógica interna, solo usas las librerías de Haskell (mtl).

Handler_T2 (Profesional): Envuelves el alias anterior en un newtype. Esto permite usar una característica de Haskell llamada GeneralizedNewtypeDeriving, que hace que el compilador escriba todo el código repetitivo por ti.

4. El Caso Práctico: El Juego del Acumulador
Para demostrar que el framework funciona, se programa una aplicación web que consiste en un juego:

Estado: Una tupla (Bool, Int) que representa si el juego está activo y la puntuación actual.

Lógica: * * conmuta (ON/OFF).

+ y - modifican la puntuación, pero solo si el juego está en ON.

Persistencia: Se utilizan Cookies de Sesión. El servidor envía un Set-Cookie para que el navegador guarde el estado y lo devuelva en la siguiente petición.

5. Resumen de Flujo de Trabajo (Controller-View-Model)
Model: Funciones puras como playChar y playString que calculan el nuevo estado.

View: Uso de la librería blaze-html para generar el código HTML (el formulario y el estado actual) desde Haskell.

Controller: * GET: Lee la sesión y muestra la página.

POST: Recoge el texto del usuario, aplica la lógica del modelo, actualiza la sesión y redirige.
