# dev-tracker

Tablero Kanban colaborativo para gestionar proyectos y tareas en equipo: crea proyectos, define tus propios estados, arrastra tareas entre columnas e invita a tus amigos a colaborar.

**Demo en vivo:** dev-tracker-lac-nine.vercel.app

## Cuenta de prueba

La aplicación no tiene registro público todavía, así que he creado 4 cuentas ficticias para que se pueda probar:

| Email           | Contraseña |
| --------------- | ---------- |
| pablo@gmail.com | 123        |
| ana@gmail.com   | 123        |
| pepe@gmail.com  | 123        |
| alex@gmail.com  | 123        |

Cuentas de prueba: no guardes información personal.

## Capturas

![Panel de proyectos (sin logear)](./docs/screenshots/01_dashboard_not_logged.png)
![Panel de proyectos (logeado)](./docs/screenshots/02_dashboard_logged.png)
![Creación de proyecto](./docs/screenshots/03_project_creation.png)
![Dashboard con proyectos creados](./docs/screenshots/04_dashboard_with_projects.png)
![Invitar a un usuario (previamente registrado)](./docs/screenshots/05_user_invite.png)
![Amistades](./docs/screenshots/06_friendships.png)
![Dentro de un proyecto](./docs/screenshots/07_workspace_project_foilsick.png)
![Añadir tarea a un proyecto](./docs/screenshots/08_workspace_add_task.png)
![Añadir estado a las tareas](./docs/screenshots/09_add_state.png)
![Añadir participante nuevo al proyecto (amistad previa)](./docs/screenshots/10_add_participants.png)
![Ver invitaciones de amistad](./docs/screenshots/11_see_friendships_requests.png)

## Funcionalidades

- **Autenticación** con email y contraseña (Supabase Auth) y rutas protegidas
- **Proyectos** con descripción y participantes; el creador figura como administrador y es el único que puede eliminarlo
- **Tablero Kanban** con arrastrar y soltar entre columnas
- **Estados personalizados** por proyecto (cada uno con categoría: por hacer, en curso, hecho)
- **Tareas** con descripción y prioridad (alta, media, baja), con vista de detalle
- **Sistema de amistades**: invitar por email, aceptar o rechazar solicitudes, eliminar amigos y notificaciones de solicitudes pendientes
- **Añadir participantes** a un proyecto entre tus amigos
- **Interfaz en español e inglés** y tema oscuro por defecto

## Tecnologías

| Área                 | Herramientas                                    |
| -------------------- | ----------------------------------------------- |
| Framework            | Next.js 16 (App Router), React 19, TypeScript   |
| Base de datos y auth | Supabase (PostgreSQL, Auth, Row Level Security) |
| Interfaz             | HeroUI v3, Tailwind CSS v4, Gravity UI Icons    |
| Arrastrar y soltar   | dnd-kit                                         |
| Internacionalización | next-intl                                       |
| Despliegue           | Vercel                                          |

## Ejecutarlo en local

Necesitas Node.js 20.9 o superior y un proyecto de Supabase propio (el plan gratuito sirve).

```bash
git clone https://github.com/pablocamesellecastro/dev-tracker.git
cd dev-tracker
npm install
cp .env.example .env.local
```

Rellena `.env.local` con los datos de tu proyecto (Supabase → Project Settings → API):

```dotenv
NEXT_PUBLIC_SUPABASE_URL=https://your-project-ref.supabase.co
NEXT_PUBLIC_SUPABASE_ANON_KEY=your-publishable-key
```

Crea las tablas descritas en la siguiente sección, ejecuta [`supabase/rls-policies.sql`](./supabase/rls-policies.sql) en el SQL Editor de Supabase y arranca la app:

```bash
npm run dev
```

Abre [http://localhost:3000](http://localhost:3000).

## Base de datos y seguridad

El esquema se creó desde el panel de Supabase, por lo que no hay migraciones en el repositorio. Estas son las tablas:

| Tabla             | Columnas principales                                                           |
| ----------------- | ------------------------------------------------------------------------------ |
| `profiles`        | `id` (= usuario de Auth), `email`                                              |
| `projects`        | `id`, `name`, `description`, `owner_id`                                        |
| `project_members` | `id`, `user_id`, `project_id`                                                  |
| `states`          | `id`, `project_id`, `name`, `category`, `position`                             |
| `tasks`           | `id`, `project_id`, `status_id`, `name`, `description`, `priority`, `position` |
| `friendships`     | `id`, `sender_id`, `receiver_id`, `status`, `created_at`                       |

**La seguridad no depende del código de la aplicación**, sino de las políticas **Row Level Security** de PostgreSQL, ya que la clave pública de Supabase viaja en el navegador. Las reglas principales:

- Solo los usuarios autenticados pueden leer perfiles.
- Un proyecto, sus estados y sus tareas solo son visibles para el creador y sus miembros.
- Una solicitud de amistad solo la puede aceptar o rechazar su destinatario.
- Solo el creador puede eliminar un proyecto.

La función `is_project_member()` evita la recursión infinita entre políticas. Todo está en [`supabase/rls-policies.sql`](./supabase/rls-policies.sql).

## Estructura

```
app/
  (auth)/login/        Inicio de sesión
  (dashboard)/         Portada y listado de proyectos
  (workspace)/         Vista de proyecto con el tablero Kanban
components/            kanban, tasks, projects, friends, auth
lib/actions.ts         Server Actions (mutaciones)
lib/supabase/          Clientes de Supabase (navegador y servidor)
messages/              Traducciones es / en
proxy.ts               Protección de rutas
```

## Decisiones técnicas

- **Server Components para leer datos** y **Server Actions para modificarlos**, con `revalidatePath` para refrescar la interfaz.
- **`proxy.ts`** comprueba la sesión en cada petición y redirige a `/login` si no la hay.
- **Row Level Security** como frontera real de seguridad, no solo la interfaz.
- **Idioma guardado en una cookie** y cargado desde el servidor con next-intl.

## Próximas mejoras

- [ ] Página de registro de usuarios
- [ ] Editar tareas existentes
- [ ] Validar a nivel de base de datos que una tarea solo use estados de su propio proyecto
- [ ] Restringir en la base de datos que solo se puedan añadir amigos como participantes
- [ ] Terminar de traducir los textos que siguen fijos en español
- [ ] Tests automáticos

## Lo que he aprendido

## Autor

**Pablo Cameselle** · [LinkedIn](https://www.linkedin.com/in/pablocamesellecastro/) · [GitHub](https://github.com/pablocamesellecastro)
