# Tasks

## 1. Herramientas

- [x] 1.1 Descargar las plantillas de exportación (Editor > Manage Export Templates) y comprobar que el gestor muestra la versión del editor como instalada
- [x] 1.2 Instalar JDK 17 y comprobar que `java -version` muestra la 17
- [x] 1.3 Instalar el Android SDK (platform-tools, build-tools y una plataforma) y comprobar que `adb version` funciona
- [x] 1.4 Configurar las rutas en Editor > Editor Settings > Export > Android y comprobar que el preset Android de Project > Export no muestra errores en rojo

## 2. Identidad y pantalla

- [x] 2.1 Crear `tools/make_icon.gd`, ejecutarlo para generar los PNG en `icons/`, asignarlos en el preset (icono principal y adaptativo) y en `application/config/icon`, y comprobar que el icono se ve en el Inspector
- [x] 2.2 Fijar el nombre "RompeBloques" y activar Immersive Mode en el preset; comprobar que la configuración queda en `export_presets.cfg`

## 3. Comportamiento Android

- [x] 3.1 Desactivar `quit_on_go_back` y añadir `handle_back()` a menú, partida, pausa y fin de partida; comprobar en escritorio simulando la notificación de atrás con una tecla de depuración (Esc) los cuatro escenarios del spec
- [x] 3.2 Aplicar la zona segura como márgenes del contenedor raíz con un mínimo de 16 px arriba; comprobar con F5 forzando un área segura simulada que el marcador baja

## 4. En el móvil

- [x] 4.1 Activar la depuración USB en el móvil, conectarlo y comprobar que `adb devices` lo lista
- [x] 4.2 Instalar con Remote Deploy y comprobar en el móvil: icono y nombre, pantalla completa, orientación bloqueada al girar, botón atrás en las cuatro pantallas y zona segura
- [x] 4.3 Jugar una partida en el móvil, mandar la app a segundo plano, volver y comprobar que la partida sigue; cerrar la app desde el menú con atrás, reabrirla y comprobar que aparece "Continuar" si se salió a mitad de partida
- [x] 4.4 Documentar en `README.md` la instalación de herramientas, la exportación y la lista de comprobación si el móvil no aparece; comprobar siguiendo los pasos escritos

## Workflow follow-up

- Archivar este change cuando el juego funcione en el móvil.
