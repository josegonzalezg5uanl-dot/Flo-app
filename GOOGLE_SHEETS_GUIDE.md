# 📊 Guía de Integración con Google Sheets

## Configuración de Google Sheets para Productivity Pulse

Esta guía te ayudará a conectar tu aplicación Productivity Pulse con Google Sheets para sincronizar automáticamente todos tus bloques de productividad.

---

## 🎯 ¿Por qué usar Google Sheets?

- ✅ **Backup Automático**: Todos tus datos respaldados en la nube
- 📊 **Análisis Avanzado**: Usa fórmulas y gráficos de Google Sheets
- 📤 **Exportación Fácil**: Descarga tus datos en CSV/Excel
- 🔄 **Sincronización**: Envío automático al guardar bloques
- 📱 **Acceso desde cualquier lugar**: Consulta tus datos en cualquier dispositivo

---

## 📋 Pasos para Configurar (5 minutos)

### Paso 1: Crear una Google Sheet

1. Ve a [Google Sheets](https://sheets.google.com)
2. Crea una nueva hoja de cálculo
3. Ponle un nombre, por ejemplo: **"Productivity Pulse Data"**

### Paso 2: Abrir el Editor de Apps Script

1. En tu Google Sheet, ve a: **Extensiones > Apps Script**
2. Se abrirá el editor de Google Apps Script
3. Borra el código de ejemplo que aparece

### Paso 3: Copiar el Script

Copia y pega este código completo en el editor:

```javascript
function doPost(e) {
  var sheet = SpreadsheetApp.getActiveSpreadsheet().getActiveSheet();
  
  // Si la hoja está vacía, agregar encabezados
  if (sheet.getLastRow() === 0) {
    sheet.appendRow(['Fecha', 'Bloque', 'Horario', 'Productividad', 'Enfoque', 'Energía', 'Logro']);
    
    // Formatear encabezados
    var headerRange = sheet.getRange(1, 1, 1, 7);
    headerRange.setFontWeight('bold');
    headerRange.setBackground('#6C63FF');
    headerRange.setFontColor('#FFFFFF');
  }
  
  var data = JSON.parse(e.postData.contents);
  
  sheet.appendRow([
    data.fecha,
    data.bloque,
    data.horario,
    data.productividad,
    data.enfoque,
    data.energia,
    data.logro
  ]);
  
  return ContentService.createTextOutput(JSON.stringify({status: 'success'}))
    .setMimeType(ContentService.MimeType.JSON);
}

function doGet(e) {
  return ContentService.createTextOutput('Productivity Pulse - Google Sheets Integration Active');
}
```

### Paso 4: Guardar el Script

1. Haz clic en el icono de **disco** 💾 o presiona `Ctrl+S` (Windows) / `Cmd+S` (Mac)
2. Pon un nombre al proyecto: **"Productivity Pulse Sync"**

### Paso 5: Implementar como Web App

1. Haz clic en **Implementar** (botón azul en la esquina superior derecha)
2. Selecciona **Nueva implementación**
3. Haz clic en el icono de ⚙️ (engranaje) junto a "Seleccionar tipo"
4. Elige **Aplicación web**

Configura lo siguiente:
- **Descripción**: "Productivity Pulse API"
- **Ejecutar como**: **Yo** (tu cuenta)
- **Quién tiene acceso**: **Cualquier usuario** (importante para que la app pueda acceder)

5. Haz clic en **Implementar**
6. Autoriza los permisos cuando te lo solicite:
   - Haz clic en **Revisar permisos**
   - Selecciona tu cuenta de Google
   - Haz clic en **Avanzado** (si aparece advertencia)
   - Haz clic en **Ir a Productivity Pulse Sync (no seguro)**
   - Haz clic en **Permitir**

### Paso 6: Copiar la URL de Web App

1. Después de implementar, verás una URL que comienza con:
   ```
   https://script.google.com/macros/s/AKfycby...
   ```
2. **¡COPIA ESTA URL COMPLETA!** La necesitarás en el siguiente paso

---

## 📱 Configurar en la Aplicación

### 1. Abrir Configuración

En la aplicación **Productivity Pulse**:
1. Ve al **Dashboard**
2. Toca el icono de ☁️ (nube) en la esquina superior derecha
3. Se abrirá la pantalla de **"Configurar Google Sheets"**

### 2. Pegar la URL

1. En el campo **"URL de Google Apps Script"**, pega la URL que copiaste
2. Toca el botón **"Probar"** para verificar la conexión
   - ✅ Si ves "Conexión exitosa", ¡perfecto!
   - ❌ Si hay error, verifica que copiaste la URL completa

3. Toca **"Guardar"** para almacenar la configuración

### 3. Habilitar Sincronización Automática (Opcional)

1. Activa el switch **"Sincronización Automática"**
2. Ahora cada vez que guardes un bloque, se enviará automáticamente a Google Sheets

### 4. Sincronizar Bloques Existentes

Si ya tienes bloques guardados:
1. Toca **"Sincronizar Todos los Bloques"**
2. Espera a que termine (verás el número de bloques sincronizados)
3. ¡Listo! Todos tus datos ahora están en Google Sheets

---

## 📊 Estructura de Datos en Google Sheets

Tu Google Sheet tendrá las siguientes columnas:

| Columna | Descripción | Ejemplo |
|---------|-------------|---------|
| **Fecha** | Fecha y hora del registro | 17/01/2026 14:30 |
| **Bloque** | Nombre del bloque horario | Mañana, Tarde, Noche |
| **Horario** | Rango de horas | 07:00 - 11:00 |
| **Productividad** | Nivel de productividad (1-5) | 5 |
| **Enfoque** | Estado de distracciones | Ninguna, Redes Sociales, etc. |
| **Energía** | Nivel de energía | Alta, Media, Baja |
| **Logro** | Logro principal del bloque | Completé el reporte mensual |

---

## 🎨 Personalizar tu Google Sheet

### Agregar Gráficos

1. **Gráfico de Productividad en el Tiempo**:
   - Selecciona las columnas "Fecha" y "Productividad"
   - Insertar > Gráfico > Gráfico de líneas

2. **Gráfico por Bloque Horario**:
   - Insertar > Gráfico > Gráfico de barras
   - Usar "Bloque" y "Productividad"

### Fórmulas Útiles

**Promedio de Productividad:**
```
=AVERAGE(D2:D)
```

**Días con Alta Productividad (≥4):**
```
=COUNTIF(D2:D,">=4")
```

**Bloque Horario Más Productivo:**
```
=INDEX(B2:B, MATCH(MAX(D2:D), D2:D, 0))
```

---

## 🔄 Uso Diario

### Con Sincronización Automática Activada:

1. Abre la app
2. Registra tu bloque de productividad
3. Toca **"Guardar Bloque"**
4. ✅ ¡Automáticamente se envía a Google Sheets!

### Sin Sincronización Automática:

1. Registra tus bloques normalmente
2. Cuando quieras sincronizar:
   - Ve a ☁️ Configurar Google Sheets
   - Toca **"Sincronizar Todos los Bloques"**
   - ✅ Todos tus bloques se suben a la vez

---

## ❓ Preguntas Frecuentes

### ¿Es seguro?

Sí, la conexión usa HTTPS y solo tú tienes acceso a tu Google Sheet. La URL del script es única y privada.

### ¿Puedo usar múltiples dispositivos?

Sí, configura la misma URL de Google Apps Script en todos tus dispositivos para compartir los datos.

### ¿Los datos se eliminan de la app?

No, los datos permanecen en tu dispositivo. Google Sheets es solo una copia de respaldo.

### ¿Qué pasa si pierdo la URL?

Ve a tu Google Sheet > Extensiones > Apps Script > Implementar > Gestionar implementaciones. Allí encontrarás tu URL.

### ¿Puedo detener la sincronización?

Sí, simplemente desactiva **"Sincronización Automática"** en la configuración.

### ¿Hay límites?

Google Apps Script tiene un límite de ~20,000 llamadas por día, lo que equivale a miles de registros. Para uso personal es más que suficiente.

---

## 🛠️ Solución de Problemas

### "Error de conexión. Verifica la URL"

- ✅ Verifica que copiaste la URL completa
- ✅ Asegúrate de haber dado los permisos necesarios
- ✅ Verifica que la implementación esté activa (no en modo "Borrador")

### "Los datos no aparecen en Google Sheets"

- ✅ Verifica que la sincronización automática esté activada
- ✅ Prueba sincronizar manualmente con "Sincronizar Todos los Bloques"
- ✅ Revisa que el script esté correctamente implementado

### "Unauthorized (401)"

- ✅ Vuelve a dar permisos en Google Apps Script
- ✅ Asegúrate de que "Quién tiene acceso" esté en "Cualquier usuario"

---

## 📧 Soporte

Si tienes problemas con la configuración:
1. Revisa esta guía paso a paso
2. Verifica que el script esté exactamente como se muestra arriba
3. Asegúrate de tener una conexión a internet estable

---

## 🎉 ¡Listo!

Ahora tu aplicación Productivity Pulse está conectada con Google Sheets. Todos tus datos de productividad estarán respaldados en la nube y podrás analizarlos con las poderosas herramientas de Google Sheets.

**¡Feliz seguimiento de productividad! 🚀**
