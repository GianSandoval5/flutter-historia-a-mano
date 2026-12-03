<!-- mobile-factory:hero -->
<div align="center">
  <h1>Historia A Mano</h1>
  <p>Bitácora privada para documentar objetos sentimentales, recuerdos y cuidados con Flutter y MobileLab SQLite.</p>
  <p>
    <a href="https://github.com/GianSandoval5/flutter-historia-a-mano/actions/workflows/ci.yml"><img alt="CI" src="https://github.com/GianSandoval5/flutter-historia-a-mano/actions/workflows/ci.yml/badge.svg?branch=main"></a>
    <a href="LICENSE"><img alt="MIT" src="https://img.shields.io/badge/license-MIT-245e57?style=flat-square"></a>
    <img alt="Framework" src="https://img.shields.io/badge/framework-Flutter-245e57?style=flat-square">
  </p>
  <p><a href="CONTRIBUTING.md">Contribuir</a> · <a href="CODE_OF_CONDUCT.md">Código de conducta</a> · <a href="SECURITY.md">Seguridad</a> · <a href="LICENSE">Licencia</a></p>
</div>

<div align="center">

# Historia a Mano

### Cuida el objeto. Conserva la historia.

[![Flutter](https://img.shields.io/badge/Flutter-3.50-02569B?logo=flutter)](https://flutter.dev/)
[![CI](https://github.com/GianSandoval5/flutter-historia-a-mano/actions/workflows/ci.yml/badge.svg)](https://github.com/GianSandoval5/flutter-historia-a-mano/actions/workflows/ci.yml)
[![Licencia MIT](https://img.shields.io/badge/licencia-MIT-6B584C.svg)](LICENSE)
[![MobileLab](https://img.shields.io/badge/MobileLab-1.1.0-B76549)](https://github.com/GianSandoval5/MobileLab)

[Problema](#el-problema) · [Funciones](#funcionalidades) · [Instalación](#instalación-desde-cero) · [MobileLab](#datos-locales-con-mobilelab) · [Pruebas](#calidad-y-pruebas) · [Arquitectura](#arquitectura)

</div>

Historia a Mano es una bitácora privada para documentar objetos sentimentales: registra su procedencia, conserva recuerdos asociados y organiza cuidados preventivos. No estima precios ni prescribe restauraciones. Los ejemplos incluidos son completamente sintéticos.

> Si el proyecto te resulta útil, una ⭐ ayuda a que más personas lo encuentren.

## El problema

Las fotografías, cartas, libros y pequeños objetos familiares suelen conservarse sin contexto. Con los años queda el objeto, pero se pierde quién lo entregó, qué momento representa o qué atención básica estaba pendiente. La aplicación reúne esa información en una ficha sencilla y consultable.

## Funcionalidades

- Colección adaptable con estados de carga, vacío, error y reintento.
- Alta validada de objetos con categoría, procedencia y significado.
- Ficha detallada con recuerdos y acciones de cuidado.
- Registro de recuerdos vinculados a cada objeto.
- Programación y finalización de cuidados preventivos.
- Resumen accesible con métricas y línea temporal.
- Eliminación confirmada y CRUD persistente mediante HTTP.

## Pantallas

El flujo contiene seis pantallas: colección, alta de objeto, detalle, nuevo recuerdo, nuevo cuidado y resumen. No se incluyen capturas inventadas; se añadirán capturas reales cuando se ejecuten los emuladores de publicación.

## Stack y versiones

| Componente | Versión/uso |
| --- | --- |
| Flutter | 3.50 estable |
| Dart | 3.14 |
| material_ui | 1.12.0 |
| http | 1.6.x |
| MobileLab | 1.1.0, Data API SQLite local |

El código usa `material_ui`, compatible con la transición del paquete Material para Flutter 3.50. Las versiones exactas resueltas quedan fijadas en `pubspec.lock` por el publicador.

## Requisitos

- Flutter 3.50 y Dart 3.14.
- Android SDK para compilar el APK de depuración.
- Python 3 para la prueba de integración.
- El binario de [MobileLab 1.1.0](https://github.com/GianSandoval5/MobileLab/releases/tag/v1.1.0).

## Instalación desde cero

```bash
git clone https://github.com/GianSandoval5/flutter-historia-a-mano.git
cd flutter-historia-a-mano
flutter pub get
mobilelab start
flutter run
```

Para Android Emulator la URL predeterminada es `http://10.0.2.2:4566`. En iOS Simulator y escritorio es `http://127.0.0.1:4566`. En un dispositivo físico usa la IP LAN del equipo donde corre MobileLab:

```bash
flutter run --dart-define=MOBILELAB_URL=http://192.168.1.20:4566
```

## Datos locales con MobileLab

[MobileLab](https://github.com/GianSandoval5/MobileLab) es un sandbox local para desarrollo y CI. Su Data API guarda documentos JSON en SQLite y mantiene los cambios después de reiniciar el proceso. No necesita cuenta, Docker ni SDK de base de datos: Flutter usa HTTP normal contra `/api/keepsakes`.

El proceso `mobilelab start` debe permanecer en ejecución mientras la app consume datos. La configuración vive en [`mobilelab.yaml`](mobilelab.yaml), el recurso en [`mobilelab/data.yaml`](mobilelab/data.yaml) y las semillas de demostración en [`mobilelab/seeds/keepsakes.json`](mobilelab/seeds/keepsakes.json).

### Instalar y comprobar el CLI

Descarga el binario de tu plataforma y `SHA256SUMS` desde la [versión 1.1.0](https://github.com/GianSandoval5/MobileLab/releases/tag/v1.1.0). Ejemplo Linux x64:

```bash
curl -LO https://github.com/GianSandoval5/MobileLab/releases/download/v1.1.0/mobilelab-linux-amd64
curl -LO https://github.com/GianSandoval5/MobileLab/releases/download/v1.1.0/SHA256SUMS
grep 'mobilelab-linux-amd64$' SHA256SUMS | sha256sum --check
chmod +x mobilelab-linux-amd64
sudo install mobilelab-linux-amd64 /usr/local/bin/mobilelab
mobilelab --version
mobilelab start
```

`GET /api/keepsakes` lista; `PUT /api/keepsakes/{id}` crea o reemplaza; `DELETE /api/keepsakes/{id}` elimina. El primer arranque crea `mobilelab/data.db`; los siguientes preservan los cambios y solo si el recurso está vacío aplican las semillas. La documentación primaria está en [Data API](https://github.com/GianSandoval5/MobileLab/blob/master/docs/data-api.md).

### Prueba real de persistencia

```bash
MOBILELAB_BIN="$(command -v mobilelab)" python3 scripts/verify_mobilelab.py
```

El script usa un directorio temporal y un puerto libre, ejecuta el adaptador Dart, detiene MobileLab, lo inicia otra vez, comprueba el documento y finalmente lo elimina. Nunca toca la base de trabajo del desarrollador.

MobileLab no es un backend de producción ni un servicio alojado. Para datos reales, implementa el mismo contrato `KeepsakeRepository` con autenticación, autorización, cifrado, copias de seguridad, observabilidad y una API remota. Consulta la [guía de sustitución](docs/integracion-remota.md).

## Calidad y pruebas

```bash
dart format --output=none --set-exit-if-changed lib test tool
flutter analyze
flutter test --coverage
flutter build apk --debug
MOBILELAB_BIN="$(command -v mobilelab)" python3 scripts/verify_mobilelab.py
```

Las pruebas cubren reglas de dominio, serialización, repositorio HTTP simulado, timeout, errores, estado y flujos de widgets. GitHub Actions repite formato, análisis, pruebas con cobertura, integración MobileLab y APK Android debug. El resultado real de la publicación se registra en `FACTORY_PROVENANCE.json`.

## Arquitectura

```text
lib/features/keepsakes/
├── domain/        # entidades y contrato del repositorio
├── data/          # DTO y adaptador HTTP de MobileLab
└── presentation/  # store, navegación y seis pantallas
```

La composición se realiza en `main.dart`: el cliente HTTP se inyecta en `MobileLabKeepsakeRepository`, y este en `KeepsakeStore`. Las pruebas sustituyen esa implementación por un repositorio en memoria sin depender de red.

## Accesibilidad y adaptación

La interfaz respeta áreas seguras, limita el ancho en pantallas grandes, permite desplazamiento, aporta etiquetas semánticas a acciones y no comunica estado solo mediante color. Los botones tienen textos explícitos y los formularios muestran errores junto al campo correspondiente.

## Limitaciones reales

- No hay sincronización cloud, cuentas ni cifrado remoto.
- No envía notificaciones del sistema; los cuidados se consultan dentro de la app.
- No almacena fotografías ni calcula valor económico.
- Las sugerencias no reemplazan a un conservador o restaurador profesional.
- El APK generado es de depuración y no está firmado para una tienda.

## Hoja de ruta

- Adjuntar fotografías locales con consentimiento explícito.
- Exportar una ficha portable por objeto.
- Filtros por categoría y cuidados próximos.
- Implementación remota del contrato con sesiones y cifrado.

## Comunidad, seguridad y licencia

Lee [CONTRIBUTING.md](CONTRIBUTING.md), [CODE_OF_CONDUCT.md](CODE_OF_CONDUCT.md), [SECURITY.md](SECURITY.md), [CHANGELOG.md](CHANGELOG.md) y [THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md). El código original se distribuye bajo [licencia MIT](LICENSE).

## Autor

**Gian Sandoval — Arquitecto Mobile**

- GitHub: https://github.com/GianSandoval5
- LinkedIn: https://www.linkedin.com/in/giansandoval/
- Web: https://giansandoval.com


## Conecta con Gian Sandoval

Si este proyecto te sirve, deja una ⭐ en el repositorio para apoyar la serie de proyectos abiertos.

- GitHub: https://github.com/GianSandoval5
- LinkedIn: https://www.linkedin.com/in/giansandoval/
- Web: https://giansandoval.com

**Gian Sandoval — Arquitecto Mobile**
