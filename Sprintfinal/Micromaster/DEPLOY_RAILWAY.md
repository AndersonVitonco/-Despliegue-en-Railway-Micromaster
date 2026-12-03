# Despliegue de MICROMASTER en Railway

Proyecto Railway: **micromaster**
ID de proyecto: `5af00831-109d-4ef3-ace0-f5e98c0dd4ea`
Entorno: `production` (`0832116a-972a-41f2-9215-4a11692de19b`)

## Arquitectura desplegada

| Servicio | Tipo | URL pública |
|---|---|---|
| `backend` | Laravel 10 / PHP 8.2 (Dockerfile) | https://backend-production-50775015.up.railway.app |
| `frontend` | React + Vite / nginx (Dockerfile) | https://frontend-production-13189cde.up.railway.app |
| `portal-clientes` | React + Vite / nginx (Dockerfile) | https://portal-clientes-production-36b7fe0a.up.railway.app |
| `mysql` | MySQL 8.0 (imagen Docker) | solo red privada |

Los dos frontends hacen las peticiones a `/api` en su propio dominio y nginx las
reenvía al backend, por lo que no hay problemas de CORS.

## Base de datos

Servicio `mysql` con volumen persistente en `/var/lib/mysql`.

Variables configuradas en el servicio `mysql`:

```
MYSQL_DATABASE=micromaster
MYSQL_USER=micromaster
MYSQL_PASSWORD=<ver panel de Railway>
MYSQL_ROOT_PASSWORD=<ver panel de Railway>
```

El backend se conecta por la red privada con `DB_HOST=mysql.railway.internal`.
Las migraciones y el seed demo se ejecutan automáticamente en el arranque del
contenedor (solo si la base está vacía).

## Variables del backend

```
APP_NAME=MICROMASTER
APP_ENV=production
APP_DEBUG=false
APP_KEY=<generada>
APP_URL=https://backend-production-50775015.up.railway.app
FRONTEND_URL=https://frontend-production-13189cde.up.railway.app,https://portal-clientes-production-36b7fe0a.up.railway.app
LOG_CHANNEL=stderr
LOG_LEVEL=info
DB_CONNECTION=mysql
DB_HOST=mysql.railway.internal
DB_PORT=3306
DB_DATABASE=micromaster
DB_USERNAME=micromaster
DB_PASSWORD=<ver panel de Railway>
SESSION_DRIVER=file
CACHE_DRIVER=file
QUEUE_CONNECTION=sync
FILESYSTEM_DISK=local
CLOUDINARY_CLOUD_NAME=jtbxthph
CLOUDINARY_API_KEY=941163187618319
CLOUDINARY_API_SECRET=<ver panel de Railway>
INTEGRATION_API_KEY=<generada>
AI_PROVIDER=gemini
GEMINI_MODEL=gemini-2.5-flash
AI_TIMEOUT=12
```

`GEMINI_API_KEY` / `OPENAI_API_KEY` son opcionales: si no se configuran, los
agentes usan el motor determinístico sobre MySQL.

## Credenciales de la demo

```
Email:    admin@micromaster.com
Password: AdminMaster2026!
```

Otros usuarios del seed: `logistica@micromaster.com`,
`produccion@micromaster.com`, `contabilidad@micromaster.com`,
`bodega1@micromaster.com`, `conductor1@micromaster.com`,
`conductor2@micromaster.com` (mismas contraseñas fuertes definidas en
`backend/database/seeders/DatabaseSeeder.php`).

## Cómo volver a desplegar

El CLI de Railway está bloqueado por la política de Control de Aplicaciones de
Windows en este equipo, así que se usa la API oficial de subida de Railway.

```powershell
$env:RAILWAY_API_TOKEN="rlwy_tu_token"
cd "C:\Users\leonx\Downloads\Despliegue en Railway Micromaster\Sprintfinal\Micromaster"
.\deploy-railway.ps1              # todo
.\deploy-railway.ps1 -Service backend
```

## Notas de producción

- El backend escucha el puerto dinámico `$PORT` (Railway lo inyecta).
- `docker/entrypoint.sh` espera a MySQL, ejecuta `migrate --force`, hace el seed
  solo si la tabla `users` está vacía y arranca `php artisan serve` con 4 workers.
- El volumen `backend-volume` conserva las fotos subidas en `storage/app`.
- Los frontends compilan con Vite dentro del Dockerfile y nginx sirve el SPA con
  fallback a `index.html`.
