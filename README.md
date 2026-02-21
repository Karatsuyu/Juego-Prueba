# 🎯 Adivina el Número — Flutter Game

Juego interactivo desarrollado en Flutter donde el jugador debe adivinar un número secreto generado aleatoriamente. Incluye múltiples modos de dificultad, animaciones, sistema de pistas, historial de intentos y récords persistentes.

## 📱 Características

### Nivel 1 — Modificaciones Básicas
- **Tema visual personalizado:** Se reemplazó el tema `indigo` por un esquema de colores `teal` moderno con gradientes.
- **Colores del AppBar y botones:** Gradiente teal en la barra superior; botones con colores dinámicos según estado (verde al ganar, rojo al perder).
- **Mensajes personalizados:** Mensajes iniciales más creativos y divertidos con emojis variados (🧠🔥🎲💡🚀).
- **Intentos ajustados:** Modo fácil con 7 intentos y modo difícil con 4 intentos (reemplazando el valor fijo de 5).

### Nivel 2 — Modificaciones Intermedias
- **Botón de Pista:** Revela si el número secreto es par o impar. Cada uso resta un intento adicional como penalización.
- **Barra de progreso (`LinearProgressIndicator`):** Muestra visualmente los intentos restantes. Cambia de color dinámicamente: verde (>60%) → amarillo (>30%) → rojo (≤30%).
- **Historial de intentos:** `ListView` que muestra todos los números intentados con colores diferenciados:
  - 🔵 Azul: número fue muy bajo
  - 🔴 Rojo: número fue muy alto
  - 🟢 Verde: número correcto

### Nivel 3 — Modificaciones Avanzadas
- **Animación de rebote:** El ícono central reproduce una animación de rebote (`ScaleTransition` + `TweenSequence`) cuando el jugador acierta.
- **`AnimatedContainer`:** El mensaje principal cambia de tamaño suavemente al ganar o perder, con transiciones de padding y fuente.
- **Sistema de puntuación con `SharedPreferences`:** Se guarda el récord (menor número de intentos) de forma persistente por modo de dificultad. Se muestra como badge en el AppBar.
- **Modo de dificultad (`SegmentedButton`):**
  - **Fácil:** Rango 1–50, 7 intentos
  - **Difícil:** Rango 1–200, 4 intentos

## 🚀 Cómo Ejecutar

1. Asegúrate de tener Flutter instalado y un emulador/dispositivo conectado.
2. Clona el repositorio:
   ```bash
   git clone <URL_DEL_REPOSITORIO>
   cd juego_1
   ```
3. Instala las dependencias:
   ```bash
   flutter pub get
   ```
4. Ejecuta la aplicación:
   ```bash
   flutter run
   ```

## 🛠️ Tecnologías Utilizadas

- **Flutter** — Framework de UI multiplataforma
- **Dart** — Lenguaje de programación
- **SharedPreferences** — Persistencia local de datos
- **Material 3** — Sistema de diseño moderno de Google

## 📂 Estructura del Proyecto

```
lib/
  main.dart    ← Archivo principal con toda la lógica del juego
```

## 👤 Autor

Proyecto desarrollado como práctica de la asignatura **Desarrollo de Aplicaciones para Dispositivos Móviles** — 2026.
