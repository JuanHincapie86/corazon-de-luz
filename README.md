<div align="center">
  <img src="docs/screenshots/icono.png" alt="Icono de Lumen" width="112" />
  <h1>Lumen</h1>
  <p><strong>Teje luz en la noche.</strong><br/>
  Un puzzle relajante de circuitos de luz, hecho con Flutter.</p>
  <p>
    <img alt="Flutter" src="https://img.shields.io/badge/Flutter-3.50.3-5ADAFD?style=flat-square&logo=flutter&logoColor=white" />
    <img alt="Dart" src="https://img.shields.io/badge/Dart-3.14.3-2BB7F6?style=flat-square&logo=dart&logoColor=white" />
    <img alt="Pruebas" src="https://img.shields.io/badge/pruebas-77%20en%20verde-8BF2CE?style=flat-square" />
    <img alt="Niveles" src="https://img.shields.io/badge/constelaciones-24-FFD28A?style=flat-square" />
  </p>
</div>

---

**Lumen** es un juego de lógica sobre una noche estrellada. Gira piezas de circuito para llevar la luz desde una fuente dorada hasta cada farol. Cuando todos los faroles brillan, la constelación despierta.

No hay reloj que te apure, ni vidas, ni anuncios: solo 24 constelaciones, una atmósfera de cristal y luz, y el placer de dejar cada pieza en su sitio.

<table>
  <tr>
    <td align="center"><img src="docs/screenshots/portada-movil.png" width="250" alt="Portada de Lumen en móvil" /><br/><sub><b>Portada</b></sub></td>
    <td align="center"><img src="docs/screenshots/tutorial-movil.png" width="250" alt="Nivel tutorial 3x3" /><br/><sub><b>Tutorial 3×3</b></sub></td>
    <td align="center"><img src="docs/screenshots/nivel-12-movil.png" width="250" alt="Nivel 12, Vía Láctea" /><br/><sub><b>Vía Láctea · nivel 12</b></sub></td>
  </tr>
  <tr>
    <td align="center"><img src="docs/screenshots/nivel-24-corazon.png" width="250" alt="Nivel final Corazón del cielo" /><br/><sub><b>Corazón del cielo · nivel 24</b></sub></td>
    <td align="center"><img src="docs/screenshots/final-celebracion.png" width="250" alt="Celebración de campaña completada" /><br/><sub><b>Celebración final</b></sub></td>
    <td align="center"><img src="docs/screenshots/mapa-completo.png" width="250" alt="Mapa de constelaciones completado" /><br/><sub><b>Mapa de constelaciones</b></sub></td>
  </tr>
</table>

### En escritorio

<p align="center">
  <img src="docs/screenshots/portada-escritorio.png" width="49%" alt="Portada de Lumen en escritorio" />
  <img src="docs/screenshots/nivel-escritorio.png" width="49%" alt="Nivel Catedral de hielo en escritorio" />
</p>

<details>
  <summary>Más capturas: progreso, ayuda y ajustes</summary>
  <br/>
  <p align="center">
    <img src="docs/screenshots/portada-progreso.png" width="250" alt="Portada con progreso" />
    <img src="docs/screenshots/como-jugar.png" width="250" alt="Diálogo Cómo jugar" />
    <img src="docs/screenshots/ajustes.png" width="250" alt="Diálogo de ajustes" />
  </p>
</details>

---

## Jugar

Requisitos: Flutter estable **3.50.3** o superior (Dart **3.14.3**), tal como se especifica en `pubspec.yaml`.

```bash
flutter pub get

# En el navegador
flutter run -d chrome

# En Windows, Android, iOS, macOS o Linux con su toolchain instalado
flutter run -d windows
```

La compilación web ya fue verificada con:

```bash
flutter build web --release
python -m http.server 8080 --directory build/web
# Abre http://localhost:8080
```

> La verificación de este proyecto se realizó sobre **Flutter Web** en Chrome (móvil y escritorio). El resto de plataformas está configurado (incluidos iconos de lanzador), pero requiere su toolchain nativo para compilarse.

## Cómo se juega

- **Toca un conducto** para girarlo 90° en sentido horario. La **fuente** dorada y los **faroles** están anclados: no se giran.
- La luz viaja entre **puertos que se miran frente a frente**. Un codo, un recto o una T solo conducen si la pieza vecina tiene el puerto opuesto.
- **Enciende todos los faroles** del tablero para completar la constelación. Las ramas sobrantes de una T pueden quedar sin usar.
- **Pistas:** tienes 3 por intento. Cada pista gira una pieza mal orientada un paso hacia la solución de referencia y cuenta como movimiento.
- **Deshacer** revierte el último giro (también las pistas). **Reiniciar** devuelve el intento a su estado inicial sin tocar el progreso de la campaña.
- **Estrellas:**
  - ★★★ Resolver sin pistas y con, como máximo, un giro más que el par.
  - ★★ Resolver con hasta cuatro giros más que el par.
  - ★ El resto de partidas resueltas.
- Completar una constelación desbloquea la siguiente. El progreso, los mejores récords y las partidas a medias se guardan automáticamente en el dispositivo.

**Teclado:** `Tab` recorre las piezas y controles; `Espacio` o `Intro` giran la pieza enfocada. `Esc` cierra los diálogos.

## Características

- **24 constelaciones** divididas en 4 capítulos de 6 niveles, con dificultad creciente: de un tutorial 3×3 a un corazón de 9×9 con 42 conductos.
- **Puzzle con reglas propias y verificables:** propagación de luz por puertos, múltiples fuentes, codos, rectos, tes y faroles.
- **Estética propia:** cielo profundo con auroras, estrellas titilantes, luciérnagas, estrella fugaz y paneles de vidrio; cada capítulo tiñe la luz de los circuitos (cian, iris, rosa y oro).
- **Todo dibujado con Canvas:** las piezas, su rotación, los pulsos de luz, el fondo y la ilustración de portada son pintura procedural; no hay imágenes externas salvo las fuentes y el icono.
- **Animaciones cuidadas:** giro con rebote, pulsos de energía a lo largo de los circuitos, faroles que respiran, entrada escalonada de la portada y celebración con estrellas.
- **Persistencia local:** campaña, récords, ajustes y partida en curso por nivel mediante `SharedPreferences`; incluye recuperación segura ante datos corruptos.
- **Accesibilidad:** etiquetas semánticas en español, acciones semánticas reales para lectores de pantalla, foco visible, navegación y giro con teclado, respeto a `MediaQuery.disableAnimations` y vibración opcional.
- **Responsive:** diseñado para caber desde 320 px de ancho hasta escritorio, con scroll cuando la altura es reducida.
- **Marca completa:** icono de app generado para Android, iOS, web, Windows y macOS; título, manifiesto PWA y favicon propios.

## Arquitectura

El proyecto sigue una separación por **capas y features**, con el dominio como centro independiente de Flutter:

```text
lib/
├── main.dart                         # Bootstrap: preferencias, controladores, runApp
├── app/
│   ├── app.dart                      # MaterialApp, providers, tema, navegación
│   └── lumen_backdrop.dart           # Fondo celeste persistente entre rutas
├── core/
│   ├── navigation/lumen_routes.dart  # Transición de rutas compartida
│   ├── theme/                        # Paleta, acentos y tipografía (Fraunces + Outfit)
│   ├── utils/formatters.dart
│   └── widgets/                      # Aurora, vidrio, botones, estrellas, logo, hero, diálogos
└── features/
    ├── game/
    │   ├── domain/
    │   │   ├── entities/             # Tile, Level, LevelResult, LevelProgress, GameSnapshot
    │   │   ├── repositories/         # GameRepository (contrato)
    │   │   └── services/             # LightNetwork, HintFinder, StarRating
    │   ├── data/
    │   │   ├── level_blueprints.dart # Datos declarativos de los 24 niveles
    │   │   ├── level_catalog.dart    # Parser, validación y catálogo por capítulos
    │   │   ├── game_data_codec.dart  # Serialización tolerante a fallos
    │   │   └── shared_preferences_game_repository.dart
    │   ├── application/
    │   │   ├── game_controller.dart  # Reglas de una partida, reloj, historial, pistas, guardado
    │   │   └── campaign_controller.dart # Progreso global, desbloqueos y récords
    │   └── presentation/
    │       ├── screens/game_screen.dart
    │       └── widgets/              # GameBoard, PuzzleTile, TilePainter, HUD, overlay de resultado
    ├── home/presentation/            # Portada, guía "Cómo jugar" y ajustes
    ├── levels/presentation/          # Mapa de constelaciones y tarjetas de nivel
    └── settings/                     # Entidad, repositorio y controlador de ajustes
```

**Reglas de dependencia**

- `domain` es Dart puro: no importa Flutter, `SharedPreferences` ni widgets. Contiene las reglas (qué puertos conectan, cuándo se resuelve, cómo se puntúa) y los contratos de persistencia.
- `data` implementa esos contratos y traduce entre JSON/blueprints y entidades.
- `application` orquesta casos de uso con `ChangeNotifier`: una sesión de juego (`GameController`) y la campaña (`CampaignController`).
- `presentation` solo pinta y traduce gestos a llamadas de los controladores. No contiene reglas del puzzle.
- La inyección de dependencias se hace con `provider` desde `LumenApp`; los tests sustituyen los repositorios por dobles en memoria.

**Decisiones interesantes**

- **Rotación visual sin saltos:** el dominio guarda la orientación módulo 4, pero la vista acumula vueltas (`turns`) para que una pieza que pasa de 270° a 0° siga girando en sentido horario.
- **Pistas deterministas:** cada nivel incluye una solución de referencia. `HintFinder` elige una pieza desalineada, priorizando las que están a un giro de su orientación final.
- **Guardado serializado:** `GameController` encadena las escrituras en una cola para que giros rápidos no dejen una instantánea antigua como última versión.
- **Instantáneas validadas:** al retomar una partida se comprueban longitud, rangos, piezas fijas, límite de pistas y que el tablero no estuviera ya resuelto; si algo no cuadra, se empieza limpio.
- **Datos a prueba de ediciones:** `LevelParser` valida en tiempo de construcción que cada nivel tenga fuente, faroles, piezas giratorias, par coherente, solución válida y estado inicial no resuelto.

## Niveles y generación

Los tableros viven en `lib/features/game/data/level_blueprints.dart` con un formato legible:

- `.` celda vacía
- `S`, `B`, `I`, `L`, `T` fuente, farol, recto, codo y tee
- El dígito final (`0`–`3`) indica cuartos de vuelta en sentido horario respecto a la orientación canónica.

Cada nivel se modela como un árbol de luz: la raíz es la fuente, las hojas son faroles y los nodos internos son conductos. El script `tool/generate_levels.py` crece caminos y ramas aleatorios con semillas fijas, asigna rotaciones iniciales desalineadas (1 o 2 giros) y comprueba con la misma lógica de propagación que el estado inicial no esté resuelto. El tutorial 3×3 es el único nivel diseñado a mano.

```bash
# Regenerar los 23 niveles algorítmicos + el tutorial manual
python tool/generate_levels.py --out tool/levels_generated.txt
python tool/assemble_blueprints.py
# → lib/features/game/data/level_blueprints.dart
```

El catálogo se valida además en `test/features/game/data/level_catalog_test.dart`: los 24 niveles deben ser resolubles, no estar resueltos al inicio, tener el par correcto y aceptar la secuencia de pistas hasta la solución.

## Pruebas y calidad

```bash
flutter analyze   # sin avisos
flutter test      # 77 pruebas
```

La suite cubre:

- **Dominio:** rotaciones, puertos, propagación de luz, fuentes múltiples, tes, ramas, ausencia de faroles, prioridad de pistas y estrellas.
- **Datos:** los 24 niveles, el parser y sus rechazos, codecs de progreso e instantáneas, incluidos datos corruptos.
- **Aplicación:** giros, deshacer, pistas y su límite, reinicio, pausa del reloj, guardado/restauración de partida, desbloqueos, fusión de récords y reinicio de campaña.
- **Interfaz:** portada, tutorial completo con celebración y salto al siguiente nivel, mapa, ajustes, ayuda, pantalla de 320 px, escritorio de 1440×960 y giro con teclado.

La verificación manual se completó con Chrome real (Puppeteer) sobre la compilación web: portada móvil y de escritorio, tutorial, nivel 12, nivel final 24, celebración de campaña, mapa completado, ayuda y ajustes. Las capturas de `docs/screenshots/` provienen de esa ejecución.

## Recursos gráficos

- **Icono:** `tool/generate_icon.py` dibuja el icono maestro de 1024 px con Pillow/numpy; `flutter_launcher_icons` lo adapta a Android, iOS, web, Windows y macOS.
- **Fuentes:** [Fraunces](https://fonts.google.com/specimen/Fraunces) (títulos) y [Outfit](https://fonts.google.com/specimen/Outfit) (interfaz), incluidas en `assets/fonts/` bajo **SIL Open Font License 1.1**; las licencias completas están junto a los archivos `.ttf`.
- **Dependencias:** `material_ui`, `provider`, `shared_preferences` y, en desarrollo, `flutter_launcher_icons`.

---

<p align="center"><sub>Hecho con calma, luz y bastantes pruebas. Que la noche te acompañe.</sub></p>
