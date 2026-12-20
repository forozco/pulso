<p align="center">
  <img src="docs/icon.png" width="128" alt="Icono de Pulso">
</p>

<h1 align="center">Pulso</h1>

<p align="center">
  App minimalista para la barra de menú de macOS que mantiene tu estado <b>en verde</b><br>
  (Teams, Slack y similares) mientras no estás tocando la computadora,<br>
  y deja la Mac despierta para que tus agentes de IA sigan trabajando.
</p>

---

## Qué hace

| | |
|---|---|
| **Tres modos** | **Presencia** (el de siempre: cursor 1 px y pantalla encendida, te mantiene en verde), **Mac despierta** (`PreventUserIdleSystemSleep`: la Mac no se duerme pero los monitores sí se apagan; ideal para dejar agentes de IA, SSH o escritorio remoto trabajando de noche) y **Pantalla encendida** (`PreventUserIdleDisplaySleep` sin mover el cursor, para agentes que usan la interfaz gráfica). El modo se recuerda entre aperturas. |
| **Mantenerte activo** | Si llevas 60 s sin tocar teclado ni ratón, mueve el cursor **1 px** y lo devuelve. No se nota, pero reinicia el contador de inactividad del sistema. Teams marca "Ausente" a los 5 min, así que nunca llega. |
| **Pantalla y sueño** | Presencia y Pantalla encendida evitan que la pantalla se apague o bloquee por inactividad; Mac despierta solo evita que la Mac se duerma. |
| **Duración** | ∞, 1 h, 2 h, 4 h o hasta el fin de tu jornada (18:00 por defecto; **clic derecho** en ese botón para elegir otra hora). Al terminar se pausa solo. |
| **Estadísticas del día** | Toques dados y tiempo en verde. Se reinician cada día. |
| **Abrir al iniciar sesión** | Interruptor en el panel (usa `SMAppService`). |
| **Icono en la barra** | Latido **verde** cuando está activo; monocromo cuando está en pausa. |

El panel imita los menús nativos de la barra de macOS: ventana con esquinas redondeadas continuas, vidrio **Liquid Glass** en macOS 26 o posterior (con respaldo al material de menú en versiones anteriores), módulos sin bordes y filas de menú con resaltado al pasar el ratón.

Atajos dentro del panel: <kbd>Espacio</kbd> pausa/reanuda · <kbd>⌘</kbd><kbd>Q</kbd> sale.

## También para IA y agentes

Pulso no solo sirve para el estado de Teams. Mientras está activo, la Mac **no se duerme ni apaga la pantalla por inactividad**, así que es útil para dejarla trabajando sola:

- **Agentes de IA** (Claude Code, Codex, Cursor y similares) que corren tareas largas mientras no estás frente a la computadora.
- **Agentes que usan la pantalla** (*computer use*): necesitan la sesión desbloqueada, y Pulso evita que se bloquee por inactividad.
- **Sesiones remotas** que dependen de que la Mac siga encendida y conectada, como Remote Control, SSH o escritorio remoto.
- **Modelos locales, compilaciones, pruebas, descargas o scripts** que tardan horas.

Para eso:

1. Elige **∞** para mantenerla despierta sin límite, o una duración si sabes cuánto va a tardar la tarea.
2. Activa **Abrir al iniciar sesión** para que Pulso arranque solo después de reiniciar.
3. Deja la Mac **conectada a la corriente**.
4. Como la pantalla se queda encendida, **baja el brillo** al mínimo si nadie la va a ver.

> **Ojo:** Pulso evita el reposo por inactividad, pero no el que provoca **cerrar la tapa** de una MacBook (salvo con pantalla externa, teclado y corriente, en modo *clamshell*). Tampoco evita que la Mac se duerma si la batería se agota.

## Requisitos

- macOS 14 Sonoma o posterior.
- Swift 5.9+: **Command Line Tools** (`xcode-select --install`) o Xcode.

## Instalación

```bash
git clone git@github.com:forozco/pulso.git
cd pulso
bash build.sh --install   # compila, copia a /Applications y abre la app
```

`bash build.sh` (sin `--install`) solo genera `build/Pulso.app`.

### Permiso de Accesibilidad

La primera vez, macOS pide permiso de **Accesibilidad** (Ajustes del Sistema › Privacidad y seguridad › Accesibilidad › activar Pulso). Solo lo necesita el modo Presencia: sin él la app no puede mover el cursor y el panel muestra un aviso con un botón para abrir Ajustes.

La app se firma localmente (firma ad-hoc), así que cada compilación es, para macOS, una app nueva. Por eso `build.sh --install` borra el permiso anterior (`tccutil reset`) y la app lo vuelve a pedir. Si aun así aparece duplicada en la lista, quítala con el botón "–" y vuelve a activarla.

## Arquitectura

El código está dividido en dos módulos de Swift Package Manager con dependencias en un solo sentido:

```
Pulso (app, SwiftUI) ──depende de──▶ PulsoCore (lógica + adaptadores del sistema)
```

```
Sources/
├── PulsoCore/                      Sin SwiftUI. Se puede probar de forma aislada.
│   ├── Domain/
│   │   ├── KeepDuration.swift          Duraciones y cálculo de la hora de fin
│   │   ├── KeepMode.swift              Modos (presencia, Mac despierta, pantalla encendida)
│   │   ├── DailyStats.swift            Estadísticas del día y su reinicio diario
│   │   ├── PresenceConfiguration.swift Umbrales (60 s de inactividad, etc.)
│   │   └── SystemPorts.swift           Protocolos hacia el sistema operativo
│   ├── Services/                   Implementaciones reales de esos protocolos
│   │   ├── SystemIdleTimeProvider.swift    Tiempo sin actividad (CGEventSource)
│   │   ├── CursorNudger.swift              Movimiento de 1 px (CGEvent)
│   │   ├── PowerAssertion.swift            Mac o pantalla despierta (IOPMAssertion)
│   │   ├── SystemAccessibilityPermission.swift
│   │   ├── LaunchAtLoginService.swift      SMAppService
│   │   └── UserDefaultsPresenceStore.swift Persistencia
│   ├── Controller/
│   │   ├── PresenceController.swift    Estado observable + bucle principal (@MainActor)
│   │   └── PresenceDependencies.swift  Inyección de dependencias (.live / dobles de prueba)
│   └── Formatting/DurationText.swift   "17 min", "2 h 5 min", "18:00"
└── Pulso/                          Solo presentación.
    ├── App/            Entrada (@main), AppDelegate, raíz de composición, icono de la barra
    ├── Panel/          Una vista por sección del panel
    ├── MenuBar/        Icono de la barra (NSStatusItem) y panel propio sin marco (NSPanel)
    └── DesignSystem/   Tema, estilos, filas de menú y vidrio Liquid Glass
Tests/PulsoCoreTests/   Pruebas unitarias del dominio y del controlador con dobles
```

Principios:

- **Puertos y adaptadores.** `PresenceController` solo conoce protocolos (`IdleTimeProviding`, `ActivitySimulating`, …). Las APIs de macOS viven en `Services/` y se eligen en un único sitio, `AppEnvironment` (raíz de composición).
- **Lógica sin interfaz.** El dominio y el controlador no importan SwiftUI; las vistas solo leen estado y llaman acciones.
- **Reloj inyectable.** El controlador recibe `clock`, y su bucle (`tick`) se puede ejecutar a mano en las pruebas sin temporizadores ni esperas.
- **Concurrencia.** El controlador es `@MainActor`: todo el estado de la interfaz se modifica en el hilo principal.
- **Ciclo de vida explícito.** `launch()` al abrir y `shutdown()` al cerrar (libera la aserción de energía y guarda estadísticas).

### Cómo funciona el bucle

Cada segundo `PresenceController.tick()`:

1. Reinicia las estadísticas si cambió el día.
2. Si la sesión tiene hora de fin y ya pasó, se pausa.
3. En modo Presencia, si hay permiso, el usuario lleva ≥ 60 s inactivo y pasaron ≥ 50 s desde el último toque, mueve el cursor 1 px.
4. Suma el tiempo activo (con tope por tick, para no contar el tiempo con la Mac dormida).

## Desarrollo

```bash
swift build            # compilar
swift test             # pruebas unitarias (requiere Xcode: las Command Line Tools no traen XCTest)
open Package.swift     # abrir en Xcode
```

GitHub Actions compila y ejecuta las pruebas en cada push y pull request (`.github/workflows/ci.yml`).

> **Nota:** la interfaz no usa `@State`. Con las Command Line Tools más recientes falta el plugin de macros de SwiftUI que `@State` necesita, así que se usa un `ObservableObject` pequeño (`HoverState`) para poder compilar sin Xcode.

Para cambiar umbrales (inactividad, separación entre toques, hora de fin por defecto) edita `PresenceConfiguration`.

## Licencia

Proyecto privado de uso personal.
