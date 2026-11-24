# Pulso

App minimalista para la barra de menú de macOS que te mantiene "en verde" (Teams, Slack, etc.).

## Cómo funciona
- Si llevas **60 s** sin tocar teclado/ratón, mueve el cursor **1 px** y lo regresa (no se nota). Teams pone "Ausente" a los 5 min, así que nunca llega.
- Mientras está activa evita que la pantalla se apague (`PreventUserIdleDisplaySleep`).
- Duraciones: ∞, 1 h, 2 h, 4 h o hasta el fin de tu jornada (18:00 por defecto; clic derecho en ese botón para cambiar la hora).
- Estadísticas del día: toques dados y tiempo en verde (se reinician cada día).
- Abrir al iniciar sesión (SMAppService). Atajos dentro del panel: `Espacio` pausa/reanuda, `⌘Q` sale.

## Compilar e instalar
Requiere macOS 14+ y las Command Line Tools (`xcode-select --install`) o Xcode.

```bash
./build.sh --install   # compila, copia a /Applications y abre
```

La primera vez macOS pedirá permiso de **Accesibilidad** (Ajustes › Privacidad y seguridad › Accesibilidad › activar Pulso). Es necesario para mover el cursor.

> Como la app se firma localmente (ad-hoc), si la vuelves a compilar puede que macOS pida el permiso otra vez: quita Pulso de la lista de Accesibilidad y vuelve a añadirlo.

## Estructura
- `Sources/Pulso/Keeper.swift` — motor (detección de inactividad, toque de cursor, temporizador, estadísticas).
- `Sources/Pulso/PanelView.swift` — interfaz del panel.
- `Sources/Pulso/PulsoApp.swift` — entrada `MenuBarExtra`.
- `Resources/` — Info.plist e icono.
