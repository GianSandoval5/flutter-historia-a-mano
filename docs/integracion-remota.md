# Sustituir MobileLab por un backend remoto

MobileLab es deliberadamente un sandbox de desarrollo y CI. Para producción conserva el contrato `KeepsakeRepository` y cambia solo la composición de dependencias en `main.dart`.

1. Diseña una API versionada que mantenga los campos de `KeepsakeDto` o añade un mapeador explícito.
2. Implementa `RemoteKeepsakeRepository` con un cliente HTTP inyectable.
3. Añade autenticación de usuario y autorización por recurso; nunca reutilices tokens de MobileLab.
4. Define cifrado en tránsito y reposo, retención, copias de seguridad y borrado de cuenta.
5. Mapea errores de red, expiración de sesión, límites y conflictos a fallos comprensibles.
6. Conserva los tests de contrato con HTTP simulado y agrega integración en un entorno aislado.
7. Cambia la URL mediante configuración segura por ambiente. No incrustes claves en el binario.

Los SDK opcionales de eventos de MobileLab no son clientes de la Data API y no sustituyen este repositorio HTTP.
