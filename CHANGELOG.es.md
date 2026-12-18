# Registro de cambios

## 2026-12-18

### Añadido
- Escaneo de cachés dyld del simulador de Xcode en `/Library/Developer/CoreSimulator/Caches` (a menudo contadas como Datos del sistema). Puede pedir contraseña de administrador.
- Escaneo de cachés de interfaz, registros, bases `state.vscdb` demasiado grandes y copias de Cursor / VS Code.
- El resumen explica que Datos del sistema no son solo archivos basura.
- Registros de cambios multilingües.

### Corregido
- Los IDs de apps usan la ruta completa para evitar colisiones de nombres.
- Los restos de Group Containers se detectan de forma exacta o con prefijo de equipo, para no borrar datos de otras apps.
- Las apps instaladas también se detectan con Spotlight.
- Se eliminan rutas de escaneo solapadas para no contar el tamaño dos veces.
- Los títulos de los elementos siguen el idioma de la interfaz.
- Al desinstalar, el espacio que sigue en la Papelera ya no se cuenta como liberado.

### Notas
- El total de Datos del sistema en Ajustes puede seguir sin coincidir.
- Los elementos de Precaución (chats, bases del editor, SDK, VM) no se seleccionan por defecto.
