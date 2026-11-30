# Time Machine Boost

> Una utilidad para macOS que controla la limitación de I/O de baja prioridad que Time Machine usa en las copias de seguridad y permite ver sus registros en tiempo real.

**Idiomas:** [English](README.md) | [简体中文](README.zh-CN.md) | Español

## Resumen

Las copias de Time Machine se tratan como I/O de baja prioridad. macOS las limita a propósito para que no ralenticen lo que estás haciendo. Este proyecto ofrece dos pequeñas herramientas para controlar esa limitación y observar lo que hace Time Machine:

- una **GUI** nativa de macOS con un interruptor;
- una **CLI/TUI** en shell puro, sin dependencias, para terminales y scripts.

> ⚠️ Desactivar la limitación puede hacer que el sistema se sienta más lento durante una copia. El ajuste solo es válido en esta sesión y se restablece al reiniciar. Mantenerlo desactivado permanentemente **no se recomienda**.

## Cómo funciona

macOS expone la limitación a través de un parámetro del kernel:

| Valor | Significado |
| --- | --- |
| `debug.lowpri_throttle_enabled = 1` | Predeterminado del sistema: la limitación está activada |
| `debug.lowpri_throttle_enabled = 0` | Modo boost: la limitación está desactivada |

El valor se aplica en tiempo de ejecución y vuelve al predeterminado tras reiniciar. Este proyecto nunca instala una configuración de arranque permanente.

## Funciones

### GUI

- Interruptor nativo que lee y muestra el estado real al iniciar.
- Cambia el valor mediante el diálogo de autorización de administrador del sistema y, después, **lo verifica leyéndolo de nuevo**, en lugar de dar por hecho que funcionó.
- Botón alternativo de “lectura con privilegios de administrador” cuando el estado no se puede leer directamente.
- Ventana de registros dedicada que transmite los logs de Time Machine en tiempo real, con opciones de limpiar y desplazamiento automático. Cerrar la ventana detiene la transmisión; la app sigue abierta.
- Compatibilidad con la Touch Bar en modelos compatibles de MacBook Pro, con el estado actual, la acción de boost y la actualización en la ventana principal. Usa el mismo flujo de autorización de administrador que los controles en pantalla.
- Interfaz trilingüe: inglés (predeterminado), 简体中文 y Español. Sigue el idioma del sistema y también se puede elegir desde la ventana principal.
- Sin dependencias de terceros.

### Shell

- CLI parametrizada: `--status`, `--on`, `--off`, `--toggle`.
- TUI interactiva en shell puro con actualización de estado, gestión de credenciales de sudo y visor de registros en vivo.
- Selección de idioma con `--lang en|zh|es`, `TIME_MACHINE_BOOST_LANG` o variables de locale (respaldo en inglés).
- Usa el mismo parámetro del kernel y el mismo comportamiento que la GUI.

## Requisitos

- macOS 13 o posterior (la GUI se desarrolló y verificó en macOS 26 / arm64)
- Una cuenta de administrador (necesaria al cambiar el valor)
- SwiftUI + AppKit para la GUI; sin dependencias de terceros
- Idiomas de la interfaz: English, 简体中文, Español

## Uso

### GUI

```sh
open TimeMachineBoost.app
```

1. El interruptor muestra el estado actual después de iniciar.
2. Al cambiarlo se abre el diálogo de autorización de administrador; tras aprobarlo, la app modifica el valor y lo verifica leyéndolo de nuevo.
3. Pulsa **Registros en tiempo real…** para abrir la ventana de logs. Si no hay ninguna copia en curso, normalmente no hay salida; ejecuta `tmutil startbackup` para iniciar una.
4. Cerrar la ventana de registros detiene la transmisión. Ábrela de nuevo desde la ventana principal para iniciar una transmisión nueva.
5. Usa el menú **Idioma** al final de la ventana para cambiar el idioma de la interfaz (English, 简体中文, Español). La app se reinicia después de confirmar.

> En este prototipo, cada cambio solicita autorización de administrador. Para “autorizar una vez y cambiar muchas veces” se necesitaría un helper LaunchDaemon con privilegios.

### Shell

```sh
chmod +x boost_time_machine_tui.sh
./boost_time_machine_tui.sh              # TUI interactiva
./boost_time_machine_tui.sh --status     # solo lee el estado, sin pedir sudo
./boost_time_machine_tui.sh --on         # activa el boost (valor 0)
./boost_time_machine_tui.sh --off        # restaura el valor predeterminado (1)
./boost_time_machine_tui.sh --toggle     # cambia directamente
./boost_time_machine_tui.sh --help
./boost_time_machine_tui.sh --lang es    # se ejecuta en español
TIME_MACHINE_BOOST_LANG=zh ./boost_time_machine_tui.sh --status
```

Precedencia del idioma: `--lang` > `TIME_MACHINE_BOOST_LANG` > `LC_ALL`/`LC_MESSAGES`/`LANG` > inglés.

Atajos de la TUI:

| Tecla | Acción |
| --- | --- |
| `Space` / `T` | Cambiar el boost |
| `O` | Activar el boost |
| `D` | Restaurar el valor predeterminado |
| `R` | Actualizar el estado |
| `A` | Renovar la autorización de sudo |
| `L` | Ver los registros de Time Machine en vivo (cualquier tecla vuelve) |
| `Q` | Salir |

## Compilar desde el código fuente

Sin dependencias de terceros; solo se necesitan las Xcode Command Line Tools.

```sh
cd App
sh build.sh                 # crea App/TimeMachineBoost.app
sh build.sh /tmp/dist       # o indica un directorio de salida
TMB_BUILD_MODE=debug sh build.sh /tmp/dist  # compilación de depuración (-Onone -g)
TMB_ARCHS="arm64 x86_64" sh build.sh /tmp/dist  # app universal
```

El flujo de publicación de GitHub Actions compila esta variante universal para
Mac con Apple Silicon e Intel.

Verifica la firma:

```sh
codesign --verify --deep --strict TimeMachineBoost.app
```

## Estructura del repositorio

```text
TimeMachineBoost/
├── README.md                 # English
├── README.zh-CN.md           # 简体中文
├── README.es.md              # Español
├── LICENSE                   # MIT
├── App/                      # GUI nativa
│   ├── Sources/              # aplicación SwiftUI
│   │   ├── TimeMachineBoostApp.swift
│   │   ├── App/              # AppDelegate, identificadores de ventana
│   │   ├── Models/           # ThrottleState, LogStore, AppLanguage
│   │   ├── Services/         # TimeMachineManager, AuthorizationManager, LogStreamManager
│   │   ├── ViewModels/       # BoostViewModel
│   │   ├── Views/            # ContentView, StatusView, LogView
│   │   └── Localization/     # búsqueda de cadenas (L10n)
│   ├── Info.plist
│   ├── build.sh
│   └── Resources/            # Localizable.strings
│       ├── en.lproj
│       ├── zh-Hans.lproj
│       └── es.lproj
└── boost_time_machine_tui.sh # TUI/CLI en shell puro
```

## Firma de código y distribución

- Los binarios publicados solo tienen **firma ad-hoc**. Este proyecto **no** está inscrito en el Apple Developer Program.
- La GUI no está firmada con Developer ID ni notarizada, por lo que macOS puede avisar de que no se puede verificar al desarrollador después de descargarla.
- **Comprueba el resumen antes de abrir nada.** Cada versión publica `SHA256SUMS` junto al archivo; verifícalo con `shasum -a 256 -c SHA256SUMS` (los resúmenes de los archivos ya publicados también están en `RELEASE_CHECKSUMS.txt`).
- Cuando el resumen coincida, abre la app: haz clic con la tecla Control y elige **Abrir**, o elimina el atributo de cuarentena en Terminal:
  ```sh
  xattr -dr com.apple.quarantine /Applications/TimeMachineBoost.app
  ```
- Si quieres distribuir la app públicamente, necesitas una cuenta de Apple Developer, un certificado Developer ID Application y notarización. Hasta entonces, considera los builds publicados como versiones personales/de prueba.
- La TUI/CLI de shell no necesita firma de código.

## Permisos

| Acción | Qué se necesita |
| --- | --- |
| Leer el estado actual | Normalmente se puede leer directamente; en entornos restringidos se necesita la lectura privilegiada |
| Cambiar el valor | Root. La GUI ejecuta `/usr/bin/osascript` con `administrator privileges`; el shell ejecuta `/usr/bin/sudo` con `/usr/sbin/sysctl`. Ambos programas privilegiados se invocan por ruta absoluta |
| Ver registros | `/usr/bin/log stream --predicate 'subsystem == "com.apple.TimeMachine"'`; normalmente no requiere administrador |

## Preguntas frecuentes

### ¿Cerrar la ventana de registros cierra la app o provoca un fallo?

No. Cerrar la ventana de registros detiene la transmisión; la app sigue en ejecución mientras haya una ventana abierta. Si la vuelves a abrir desde la ventana principal, se inicia una transmisión nueva. Si aun así la app se cierra de forma inesperada, adjunta el informe de fallo.

### ¿Por qué no hay una opción de “activar automáticamente al iniciar”?

Es una omisión deliberada. Ese parámetro protege la capacidad de respuesta del sistema durante las copias y no se recomienda mantenerlo desactivado permanentemente. Una versión persistente necesitaría un LaunchDaemon y una advertencia de riesgo explícita en la interfaz.

### ¿El cambio se aplicó pero el estado no cambió?

La app verifica el resultado leyendo el valor después de cada cambio. Si la verificación falla, muestra “el comando se ejecutó pero la verificación no devolvió el valor esperado”, en lugar de fingir que todo funcionó. Confirma que tu versión de macOS todavía admite este parámetro.

## Accesibilidad

La GUI de SwiftUI incorpora etiquetas, valores y sugerencias de VoiceOver en sus controles principales; anuncia el resultado de los cambios de boost, las actualizaciones, las autorizaciones canceladas y los fallos; da nombre al visor de registros en lugar de anunciar cada línea; y mantiene los botones legibles cuando el tamaño del texto aumenta. Los textos de accesibilidad están localizados en English, 简体中文 y Español.

Límite honesto: esta revisión la escribieron y probaron desarrolladores videntes. No la ha probado una persona usuaria de lector de pantalla ni se ha auditado conforme a WCAG, así que «no encontramos problemas» no significa que la app sea totalmente accesible. Si algo te bloquea, cuéntanos qué operación, qué atajo de VoiceOver o qué ajuste del sistema estaba implicado.

## Historial de versiones

- **v0.6.3**: controles de Touch Bar en la ventana principal y compilaciones universales para Apple Silicon e Intel. La publicación valida las tres localizaciones y se ejecuta en macOS 15.
- **v0.6.2**: Corrección de seguridad en la TUI/CLI de shell: `sysctl` y `sudo` se invocan desde rutas absolutas fijas en lugar de resolverse por `PATH` (CWE-426, CWE-427). Los archivos publicados incluyen ahora resúmenes SHA-256 y `.github/workflows/release.yml` compila y publica las versiones desde el código fuente.
- **v0.6.1**: Revisión de accesibilidad de la GUI de SwiftUI (etiquetas, valores y sugerencias de VoiceOver; anuncio del resultado de los cambios de boost, actualizaciones, autorizaciones canceladas y fallos; semántica del visor de registros; diseño de los botones con texto grande). Sin verificar con una persona usuaria de lector de pantalla.
- **v0.6.0**: la GUI se reescribió en Swift + SwiftUI (mismas funciones, modelo de autorización y comportamiento de los registros; el interruptor ahora refleja siempre el estado real).
- **v0.5.2**: añadido el icono personalizado de la app.
- **v0.5.1**: corregido el interruptor que quedaba deshabilitado hasta pulsar “Actualizar estado” tras iniciar.
- **v0.5**: selector de idioma en la ventana principal (English / 简体中文 / Español).
- **v0.4**: interfaz trilingüe (inglés predeterminado, 简体中文, Español) en GUI y herramientas de shell.
- **v0.3**: corregido el fallo al cerrar la ventana de registros; ahora se detiene y se oculta.
- **v0.2**: añadida la ventana de registros de Time Machine en tiempo real.
- **v0.1**: prototipo inicial del interruptor GUI.

## Licencia

Publicado bajo la [MIT License](LICENSE).

Copyright © 2026 QUARTETTO D'ARCHI
