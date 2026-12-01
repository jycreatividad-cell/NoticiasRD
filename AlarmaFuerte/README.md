# Alarma Fuerte (iPhone)

App de alarmas para iPhone que usa **AlarmKit** (iOS 26). Las alarmas suenan como la del Reloj:
**con el iPhone bloqueado, en modo silencio y con Concentración activada.**

## Qué puedes personalizar
- Hora y días de repetición (L–D, "Lunes a viernes", "Fines de semana"…)
- Nombre y emoji de la alarma
- Sonido: Sirena, Pitido digital, Timbre clásico, Emergencia (todos grabados al volumen máximo) o el del sistema. Botón ▶︎ para probarlos.
- Posponer: sí/no y de 1 a 30 minutos
- Color de la alarma

## Instalarla en tu iPhone
Necesitas una **Mac con Xcode 26** y un iPhone con **iOS 26 o superior**.

1. En la Mac: `brew install xcodegen`
2. En esta carpeta: `xcodegen` → crea `AlarmaFuerte.xcodeproj`
3. Ábrelo, en **Signing & Capabilities** elige tu Apple ID (Team) en los dos targets
   (AlarmaFuerte y AlarmaWidget) y cambia `com.tunombre` por algo tuyo.
4. Conecta el iPhone, selecciónalo y pulsa ▶︎ Run.
5. En el iPhone: Ajustes > General > VPN y gestión de dispositivos → confía en tu certificado.
6. Al abrir la app, toca **Permitir alarmas fuertes**.

Con un Apple ID gratis la app caduca a los 7 días (vuelve a darle Run). Con la cuenta de
desarrollador (99 USD/año) dura 1 año.

## Para que suene lo más alto posible
iOS no deja que ninguna app suba el volumen del sistema por su cuenta. Las alarmas usan el
volumen de **Ajustes > Sonidos y vibraciones > Tonos y alertas**:
- Pon esa barra **al máximo**.
- Desactiva **Cambiar con botones** para que no la bajes sin querer.
- Los sonidos incluidos ya están normalizados al máximo nivel posible (0 dB).

## Sonidos propios
Mete un archivo `.wav`, `.caf` o `.aiff` (máx. 30 s) en `Sounds/` y agrégalo a `AlarmSound`
en `App/Models.swift`.
