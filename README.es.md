# Limpiador de datos del sistema

Utilidad nativa de macOS (SwiftUI) para recuperar espacio que suele aparecer como **Datos del sistema** en Ajustes del Sistema → General → Almacenamiento.

[English](README.md) · [简体中文](README.zh-Hans.md) · [日本語](README.ja.md) · [Deutsch](README.de.md) · [Français](README.fr.md) · [한국어](README.ko.md)

## Novedades

Consulta [CHANGELOG.es.md](CHANGELOG.es.md). Esta versión: caché dyld del simulador, detección de bases Cursor/VS Code demasiado grandes, restos más seguros y espacio liberado más exacto.

## Funciones

- Escanea cachés, gestores de paquetes, modelos de IA, archivos de desarrollo, contenedores/VM, Application Support, sandbox, instantáneas, Papelera, etc.
- Etiquetas de riesgo: Seguro / Precaución / Solo ver
- Desinstalar apps (a la Papelera) y limpiar restos
- Detectar restos huérfanos tras desinstalaciones
- Idiomas: chino simplificado, inglés, japonés, alemán, francés, coreano, español
- **Por defecto usa el idioma del sistema**; se puede cambiar en la app

## Requisitos

- macOS 14+
- Xcode / Swift 5.9+

## Compilar y ejecutar

```bash
./scripts/build_app.sh
open dist/系统数据清除器.app
```

## Acceso completo al disco

Si el escaneo parece incompleto: **Ajustes del Sistema → Privacidad y seguridad → Acceso completo al disco**.

## Seguridad

- Empiece por elementos «Seguro»
- «Precaución» puede borrar chats, modelos, VM o datos de apps
- No se eliminan archivos del sistema de macOS
- Los totales suelen diferir de Ajustes del Sistema

## Licencia

**Personal-Free Commercial-Restricted (PFCR-1.0)** — ver [LICENSE](LICENSE)

- Uso personal no comercial: **gratis**
- Uso comercial / desarrollo derivado comercial: **requiere autorización** — ver [COMMERCIAL.md](COMMERCIAL.md)
