# TareApp

Organizador de tareas y proyectos escolares. Proyecto de Fundamentos de Desarrollo Móvil (Flutter).

## Cómo ejecutarlo

```
flutter pub get
flutter run
```

Se necesita un celular Android conectado o un emulador (la app usa SQLite, cámara y notificaciones, así que no funciona en web).

## Estructura

```
lib/
  main.dart                 Tema, idioma y rutas nombradas
  utils.dart                Funciones de ayuda (fechas, colores, cifrado, diálogos)
  db/base_datos.dart        SQLite (sqflite): tablas usuarios, materias y tareas + CRUD
  models/                   Usuario, Materia, Tarea
  services/sesion.dart      Sesión local con shared_preferences y tema claro/oscuro
  services/notificaciones.dart  Recordatorios con flutter_local_notifications
  widgets/tarea_tile.dart   Tarjeta de tarea
  screens/
    login, registro, recuperar        Módulo 1: Autenticación
    inicio_screen                     Barra de navegación inferior (NavigationRail en tablet)
    pendientes_screen                 Módulo 2: Panel de pendientes
    calendario_screen                 Módulo 3: Calendario (table_calendar)
    materias, materia_detalle, materia_form   Módulo 4: Materias
    tarea_detalle, tarea_form         Módulo 5: Tarea
    perfil, editar_perfil             Cuenta de usuario
```

## Requisitos del curso

- **CRUD con SQLite:** materias y tareas (alta, consulta, edición y eliminación).
- **Autenticación:** registro, inicio de sesión, recuperar acceso; contraseña cifrada con SHA-256 y sesión guardada.
- **Gestos:** deslizar una tarea a la derecha la completa y a la izquierda la elimina; pulsación sostenida abre acciones rápidas; deslizar hacia abajo actualiza la lista; deslizar entre meses en el calendario; zoom con dos dedos en la foto.
- **Hardware:** cámara (image_picker) y notificaciones locales.
- **Adaptable:** en pantallas de 700 px o más se usa NavigationRail y el panel de pendientes muestra lista y detalle lado a lado; el calendario se acomoda en horizontal.
- **Material Design 3** con tema claro y oscuro.
