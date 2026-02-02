# 🚀 Productivity Pulse

Aplicación de autoevaluación de productividad basada en segmentos de 4 horas con diseño **Dark Mode Premium** y **sincronización con Google Sheets**.

## ✨ Características Principales

### 📝 Registro de Bloques de 4 Horas
- **Bloques Configurables**: 
  - ⚙️ **Personaliza tus bloques de tiempo**
  - 🕐 **Configura horarios personalizados**
  - 📝 **Nombra tus bloques**
  - ➕ **Agrega hasta 10 bloques**
  - 🗑️ **Elimina bloques no necesarios**
  - 🔄 **Restaura valores por defecto**
  - ✅ **Validación automática de solapamientos**
  
- **Bloques por Defecto**:
  - 🌅 Mañana (07:00-11:00)
  - 🌤️ Tarde (11:00-15:00)
  - 🌙 Noche (15:00-19:00)

- **Evaluación de Productividad**: Sistema de calificación con 5 estrellas ⭐
- **Estado de Enfoque**: Seguimiento de distracciones
  - ✅ Ninguna
  - 📱 Redes Sociales
  - 🔔 Interrupciones
  - 😴 Fatiga

- **Nivel de Energía**: Indicadores visuales tipo batería 🔋
  - 🟢 Alta
  - 🟡 Media
  - 🔴 Baja

- **Logro Principal**: Campo de texto para registrar tu mayor logro del bloque

### 📊 Dashboard Interactivo
- Resumen del día actual con promedio de productividad
- Vista de todos los bloques completados hoy
- Indicadores de color semafórico (verde/amarillo/rojo)
- Tarjetas visuales con gradientes y efectos de glow
- **☁️ Indicador de sincronización con Google Sheets**

### 📅 Historial de 7 Días
- Visualización organizada por días
- Promedio diario de productividad
- Acceso rápido a todos los registros
- Posibilidad de eliminar registros antiguos

### 💡 Insights Inteligentes
- **Bloque Más Productivo**: Descubre en qué horario eres más productivo
- **Gráfico de Barras**: Visualización de productividad por bloque horario
- **Principal Distracción**: Identifica tu distracción más frecuente
- **Estadísticas Generales**:
  - Total de bloques registrados
  - Promedio global de productividad
  - Bloques de alta productividad (4-5 estrellas)

### ☁️ **NUEVA: Integración con Google Sheets**
- **Backup Automático**: Todos tus datos respaldados en la nube
- **Sincronización Automática**: Envía bloques automáticamente al guardar
- **Sincronización Manual**: Sube todos los bloques cuando quieras
- **Análisis Avanzado**: Usa fórmulas y gráficos de Google Sheets
- **Exportación**: Descarga tus datos en CSV/Excel
- **Acceso Multiplataforma**: Consulta tus datos desde cualquier dispositivo

### 📝 **NUEVA: Gestión Completa de Tareas**
- **Crear Tareas**: Formulario completo con título, descripción, prioridad y tiempo estimado
- **Matriz de Eisenhower**: Clasifica tareas en Q1 (Urgente), Q2 (Planificar), Q3 (Delegar), Q4 (Eliminar)
- **Lista de Tareas**: Vista organizada con filtros por prioridad y estado
- **Toggle Pendientes/Completadas**: Alterna entre tareas activas y finalizadas
- **Editar Tareas**: Modificación completa de cualquier tarea existente
- **Marcar como Completada**: Checkbox rápido para completar tareas
- **Eliminar Tareas**: Eliminación individual con confirmación
- **Limpieza Masiva**: Eliminar todas las tareas completadas de una vez
- **Estadísticas**:
  - Total de tareas creadas
  - Tareas pendientes
  - Tareas completadas
  - Distribución por prioridad (Q1-Q4)
- **Diseño Premium**: Tarjetas coloridas por prioridad con badges visuales
- **Almacenamiento Local**: Persistencia con Hive

### ⏱️ **ACTUALIZADO: Cronómetro Personalizable con Matriz de Eisenhower**
- **Configuración Flexible**: El usuario puede programar la duración exacta del cronómetro
- **Presets Rápidos**: Botones para 15, 25, 30, 45, 60 y 90 minutos
- **Slider Personalizado**: Ajuste fino de 1 a 120 minutos (2 horas)
- **Timer Visual Circular**: Temporizador con progreso visual y colores
- **Matriz de Eisenhower (Priorización de Tareas)**:
  - 🔴 **Q1**: Importante y Urgente (Crisis, emergencias)
  - 🟢 **Q2**: Importante y No Urgente (Planificación, desarrollo)
  - 🟠 **Q3**: No Importante pero Urgente (Interrupciones, delegables)
  - 🔵 **Q4**: No Importante ni Urgente (Distracciones, eliminar)
- **Selección de Prioridad**: Antes de cada sesión, selecciona el cuadrante de tu tarea
- **Historial Clasificado**: Todas las sesiones guardadas muestran su prioridad asociada
- **Controles Completos**: Play, Pause, Reset, Guardar
- **Seguimiento de Sesiones**: Historial de todas las sesiones del día con prioridades
- **Estadísticas del Día**:
  - Sesiones completadas
  - Tiempo total de trabajo
  - Racha de días consecutivos
- **Diseño Premium**: Interfaz dark mode con gradientes y efectos
- **Guardado Manual**: Opción de guardar sesiones incluso cuando no se completan

📖 **[Ver Guía Completa de Google Sheets](GOOGLE_SHEETS_GUIDE.md)**

## 🎨 Diseño Dark Mode Premium

### Paleta de Colores
- **Fondo Oscuro**: `#1A1A2E` - Base principal
- **Tarjetas**: `#16213E` - Superficie de tarjetas
- **Gradiente Principal**: Púrpura (`#6C63FF`) a Azul (`#4A90E2`)
- **Acentos Vibrantes**: Colores neón para indicadores

### Elementos Visuales
- ✨ Efectos de glow en iconos activos
- 🎨 Gradientes suaves en tarjetas y botones
- 💫 Animaciones fluidas en transiciones
- 🌈 Chips coloridos para selección de opciones
- 📊 Gráficos interactivos con fl_chart

## 🛠️ Tecnologías Utilizadas

### Framework & Lenguaje
- **Flutter 3.35.4**: Framework multiplataforma
- **Dart 3.9.2**: Lenguaje de programación

### Dependencias Principales
- `hive 2.2.3` + `hive_flutter 1.1.0`: Base de datos local NoSQL
- `provider 6.1.5+1`: Gestión de estado
- `fl_chart 0.69.2`: Gráficos y visualizaciones
- `intl 0.19.0`: Internacionalización en español
- `http 1.5.0`: Cliente HTTP para Google Sheets API
- `shared_preferences 2.5.3`: Almacenamiento de configuración

### Arquitectura
```
lib/
├── models/              # Modelos de datos (Hive)
│   ├── productivity_block.dart
│   └── productivity_block.g.dart
├── services/            # Capa de servicios
│   ├── productivity_service.dart
│   └── google_sheets_service.dart  # ⭐ NUEVO
├── providers/           # Gestión de estado (Provider)
│   └── productivity_provider.dart
├── screens/             # Pantallas principales
│   ├── dashboard_screen.dart
│   ├── add_block_screen.dart
│   ├── history_screen.dart
│   ├── insights_screen.dart
│   └── google_sheets_config_screen.dart  # ⭐ NUEVO
├── widgets/             # Componentes reutilizables
│   ├── star_rating.dart
│   ├── energy_battery.dart
│   ├── distraction_chips.dart
│   └── productivity_card.dart
├── theme/               # Temas y estilos
│   └── app_theme.dart
└── main.dart            # Punto de entrada
```

## 🚀 Cómo Usar la Aplicación

### 1️⃣ Registrar un Bloque (⏱️ < 30 segundos)
1. En el **Dashboard**, presiona el botón flotante **"+ Agregar"**
2. Selecciona tu **bloque horario** (Mañana/Tarde/Noche)
3. Califica tu **productividad** con las estrellas (1-5)
4. Indica tu **estado de enfoque** (distracciones)
5. Selecciona tu **nivel de energía** (Baja/Media/Alta)
6. Escribe tu **logro principal** (opcional)
7. Presiona **"Guardar Bloque"**

### 2️⃣ Ver Dashboard
- Observa tu **promedio del día** en un círculo grande
- Revisa todos los **bloques completados hoy**
- Los colores te indican el nivel: 🟢 Alto | 🟡 Medio | 🔴 Bajo

### 3️⃣ Explorar Historial
- Ve a la pestaña **"Historial"**
- Navega por los **últimos 7 días**
- Cada día muestra su promedio y bloques registrados
- Puedes eliminar bloques antiguos si lo deseas

### 4️⃣ Analizar Insights
- Ve a la pestaña **"Insights"**
- Descubre tu **horario más productivo**
- Visualiza el **gráfico de barras** de productividad
- Identifica tu **principal distracción**
- Revisa tus **estadísticas generales**

### 5️⃣ **NUEVO: Usar Pomodoro Timer** ⏱️
1. Ve a la pestaña **"Pomodoro"** en la barra inferior
2. Elige el tipo de sesión (Trabajo, Descanso Corto, Descanso Largo)
3. Presiona **"Iniciar"** para comenzar el temporizador
4. El timer cuenta regresivamente mostrando el progreso visual
5. Puedes **Pausar**, **Resetear** o **Saltar** la sesión
6. Al completarse, avanza automáticamente al siguiente tipo
7. Visualiza tus estadísticas del día: sesiones completadas y racha

### 6️⃣ **NUEVO: Configurar Google Sheets** ☁️
1. En el **Dashboard**, toca el icono de ☁️ (nube) en la esquina superior derecha
2. Sigue la guía paso a paso para configurar Google Apps Script
3. Copia el código del script y despliégalo como Web App
4. Pega la URL generada en la aplicación
5. Activa **"Sincronización Automática"** (opcional)
6. ¡Listo! Tus datos ahora se respaldan en Google Sheets

📖 **[Guía Detallada de Configuración](GOOGLE_SHEETS_GUIDE.md)**

## 💾 Almacenamiento de Datos

La aplicación utiliza **Hive** (base de datos NoSQL local) para guardar todos tus registros:
- ✅ **Persistencia automática**: Los datos se guardan localmente
- 🔒 **Privacidad total**: Todo se almacena en tu dispositivo
- ⚡ **Acceso rápido**: Consultas instantáneas sin conexión a internet
- 📦 **Ligero y eficiente**: Optimizado para rendimiento móvil

## 🎯 Objetivos de la Aplicación

1. **Velocidad**: Registro completo en menos de 30 segundos
2. **Visualización**: Interfaz clara y fácil de entender
3. **Insights**: Análisis automático de patrones de productividad
4. **Minimalismo**: Sin distracciones, enfoque en lo esencial
5. **Motivación**: Sistema de colores semafóricos para feedback instantáneo

## 📱 Plataformas Soportadas

- ✅ **Android** (APK disponible)
- ✅ **Web** (Preview en navegador)
- 🔄 **iOS** (Requiere configuración adicional)

## 🎨 Capturas de Pantalla

La aplicación sigue el estilo **Dark Mode Premium** con:
- Fondo oscuro profundo
- Gradientes púrpura-azul
- Efectos de glow en elementos activos
- Chips coloridos para opciones
- Gráficos animados e interactivos

## 📄 Licencia

Este proyecto fue creado como demostración de una aplicación Flutter completa con gestión de estado, almacenamiento local y visualización de datos.

---

**Desarrollado con ❤️ usando Flutter**
