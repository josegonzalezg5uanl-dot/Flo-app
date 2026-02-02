# 📅 Guía: Cómo Modificar los Bloques de Horario

## 🎯 Funcionalidad Implementada

Los bloques de horario **ya están completamente implementados y funcionando**. Puedes cambiar las horas de inicio y fin de cada bloque según tus necesidades.

---

## 🚀 Cómo Acceder a la Configuración

### **Paso 1: Abrir Configuración de Bloques**

1. Ve al **Dashboard** (primera pestaña)
2. En la parte superior derecha, busca el ícono **⚙️ (engranaje)**
3. Tap en el ícono ⚙️
4. Se abrirá la pantalla **"Configurar Bloques"**

```
Dashboard
┌─────────────────────────────────┐
│  Dashboard          ⚙️  ☁️      │  ← Tap aquí en ⚙️
└─────────────────────────────────┘
```

---

## ✏️ Cómo Modificar las Horas de un Bloque

### **Opción 1: Editar Bloque Existente**

**Paso a Paso:**

1. **Tap en cualquier bloque** de la lista
2. Se abre un diálogo con 3 campos:
   - **Nombre del Bloque** (puedes cambiarlo)
   - **Hora de Inicio** ← Tap aquí para cambiar
   - **Hora de Fin** ← Tap aquí para cambiar

3. **Cambiar Hora de Inicio:**
   - Tap en "Hora de Inicio"
   - Se abre el selector de tiempo (TimePicker)
   - Selecciona la hora y minutos
   - Tap "OK"

4. **Cambiar Hora de Fin:**
   - Tap en "Hora de Fin"
   - Se abre el selector de tiempo (TimePicker)
   - Selecciona la hora y minutos
   - Tap "OK"

5. **Guardar Cambios:**
   - Tap en "Guardar"
   - Los cambios se aplican inmediatamente

**Ejemplo Visual:**
```
┌────────────────────────────────────┐
│ Editar Bloque                      │
├────────────────────────────────────┤
│                                    │
│ Nombre del Bloque                  │
│ [Mañana____________]               │
│                                    │
│ 🕐 Hora de Inicio    ← TAP AQUÍ   │
│    07:00                           │
│                                    │
│ 🕐 Hora de Fin       ← TAP AQUÍ   │
│    11:00                           │
│                                    │
│         [Cancelar]  [Guardar]      │
└────────────────────────────────────┘
```

---

## ➕ Cómo Agregar un Nuevo Bloque

**Paso a Paso:**

1. En la pantalla "Configurar Bloques"
2. Scroll hacia abajo
3. Tap en **"+ Agregar Bloque"**
4. Se abre el mismo diálogo de edición
5. Configura:
   - **Nombre**: Dale un nombre descriptivo
   - **Hora de Inicio**: Selecciona con TimePicker
   - **Hora de Fin**: Selecciona con TimePicker
6. Tap en **"Guardar"**

**Ejemplo:**
```
Agregar bloque "Descanso":
- Nombre: Descanso
- Inicio: 13:00
- Fin: 14:00
```

---

## 🗑️ Cómo Eliminar un Bloque

**Paso a Paso:**

1. En la pantalla "Configurar Bloques"
2. Localiza el bloque que quieres eliminar
3. Tap en el ícono **🗑️** (basura) a la derecha
4. Confirma la eliminación
5. El bloque se elimina

**Nota:** No puedes eliminar el último bloque. Debe haber al menos 1 bloque configurado.

---

## 🔄 Restaurar Valores por Defecto

Si quieres volver a la configuración original:

1. En la pantalla "Configurar Bloques"
2. Tap en el ícono **↻** (restaurar) en la parte superior derecha
3. Confirma la restauración
4. Los bloques se resetean a:
   - Mañana: 07:00 - 11:00
   - Tarde: 11:00 - 15:00
   - Noche: 15:00 - 19:00

---

## ⚠️ Validaciones Automáticas

### **Solapamiento de Bloques**

El sistema **NO permite** que los bloques se solapen:

```
❌ INCORRECTO (se solapa):
Bloque 1: 08:00 - 12:00
Bloque 2: 11:00 - 15:00
         ↑ Se solapa entre 11:00 y 12:00

✅ CORRECTO (sin solapamiento):
Bloque 1: 08:00 - 12:00
Bloque 2: 12:00 - 16:00
         ↑ Inicia exactamente cuando termina el anterior
```

**Si intentas guardar bloques que se solapan:**
- Recibirás un mensaje: *"Los bloques se solapan. Por favor, verifica los horarios."*
- El cambio NO se guardará
- Debes corregir las horas antes de guardar

---

## 💡 Ejemplos de Configuraciones

### **Ejemplo 1: Jornada Laboral 9-5**
```
1. Mañana:          09:00 - 12:00
2. Después Almuerzo: 13:00 - 17:00
```

**Cómo configurar:**
1. Editar "Mañana": 09:00 - 12:00
2. Editar "Tarde": 13:00 - 17:00
3. Eliminar "Noche"

---

### **Ejemplo 2: Estudiante con 4 Bloques**
```
1. Clases Mañana:   08:00 - 11:00
2. Clases Tarde:    11:00 - 14:00
3. Estudio:         16:00 - 19:00
4. Proyectos:       19:00 - 22:00
```

**Cómo configurar:**
1. Editar bloques 1, 2, 3
2. Agregar bloque 4
3. Ajustar nombres y horarios

---

### **Ejemplo 3: Freelancer Flexible**
```
1. Deep Work:       10:00 - 13:00
2. Reuniones:       14:00 - 16:00
3. Admin:           16:00 - 18:00
4. Proyectos:       20:00 - 23:00
```

---

### **Ejemplo 4: Trabajador Nocturno**
```
1. Turno Noche:     22:00 - 02:00
2. Descanso:        02:00 - 04:00
3. Turno Madrugada: 04:00 - 08:00
```

---

## 🎯 Consejos de Uso

### **1. Planifica Tu Día**
- Define bloques según tu rutina real
- No necesitas cubrir todo el día (24h)
- Solo crea bloques para tiempo productivo

### **2. Nombres Descriptivos**
- "Deep Work" en lugar de "Mañana"
- "Reuniones" en lugar de "Tarde"
- "Admin" en lugar de "Noche"

### **3. Bloques Realistas**
- Duración mínima recomendada: 1 hora
- Duración máxima recomendada: 4 horas
- Incluye tiempo para descansos

### **4. Revisa y Ajusta**
- Prueba tu configuración por 1 semana
- Ajusta según necesites
- No hay límite de cambios

---

## 🔍 Solución de Problemas

### **No puedo cambiar la hora**
- **Solución**: Asegúrate de hacer tap directamente en el campo "Hora de Inicio" o "Hora de Fin"
- El TimePicker debería aparecer automáticamente

### **Me dice que los bloques se solapan**
- **Solución**: Verifica que:
  - La hora de fin de un bloque ≤ hora de inicio del siguiente
  - No hay dos bloques con horarios que se cruzan

### **No puedo eliminar un bloque**
- **Solución**: Debe haber al menos 1 bloque configurado
- Si solo tienes 1 bloque, no podrás eliminarlo
- Primero agrega otro bloque, luego elimina el que no quieres

### **Los cambios no se guardan**
- **Solución**: Asegúrate de:
  - Presionar "Guardar" después de editar
  - No haya errores de solapamiento
  - Los horarios sean válidos (inicio < fin)

---

## 📝 Verificación Rápida

**Para probar que funciona:**

1. Dashboard → Tap ⚙️
2. Tap en primer bloque "Mañana"
3. Tap en "Hora de Inicio"
4. Cambia a 06:00
5. Tap "OK"
6. Tap en "Hora de Fin"
7. Cambia a 10:00
8. Tap "OK"
9. Tap "Guardar"
10. ✅ El bloque ahora es 06:00 - 10:00

---

## 🎉 Resumen

✅ **La funcionalidad está COMPLETA y FUNCIONANDO**
✅ **Puedes cambiar las horas cuando quieras**
✅ **TimePicker integrado para fácil selección**
✅ **Validación automática de solapamientos**
✅ **Cambios se guardan permanentemente**
✅ **Restauración a valores por defecto disponible**

---

## 🔗 Acceso Directo

**URL de la App**: https://5060-if0v7mqqqknd0xx7g0jii-c07dda5e.sandbox.novita.ai

**Ruta de Acceso**:
```
Dashboard → ⚙️ → Tap en bloque → Modificar horas → Guardar
```

---

**¡Todo está listo para que personalices tus bloques de tiempo!** 🚀
