# planilla-backend

API REST de **Planilla Web**, el sistema interno de planillas de movilidad. Construida con NestJS + Prisma + PostgreSQL.

| Repo | Descripción |
|------|-------------|
| [planilla-web](https://github.com/djfernandez/planilla-web) | Paraguas: visión general y `docker-compose` de desarrollo local |
| **planilla-backend** | API REST (este repo) |
| [planilla-frontend](https://github.com/djfernandez/planilla-frontend) | Aplicación Next.js |
| [planilla-docs](https://github.com/djfernandez/planilla-docs) | Arquitectura C4, secuencias y modelo de datos |
| [planilla-terraform](https://github.com/djfernandez/planilla-terraform) | Infraestructura en Azure |

## Stack

| Capa | Tecnología |
|------|-----------|
| Framework | NestJS 10, TypeScript |
| Auth | Passport JWT (cookies httpOnly) y refresh tokens rotativos |
| ORM | Prisma 5 |
| Base de datos | PostgreSQL 16 |
| Archivos | Filesystem local en `STORAGE_ROOT` |

## Desarrollo local

Requisitos: Node.js 20+ y un PostgreSQL accesible. Para levantar solo la base de datos, usa el `docker-compose` del repo paraguas: `docker compose up postgres`.

```bash
cp .env.example .env
npm install
npm run prisma:generate
npx prisma migrate deploy
npm run seed
npm run start:dev
```

La API queda en `http://localhost:3001/api` y el health check en `GET /api/health`.

## Variables de entorno

| Variable | Descripción |
|----------|-------------|
| `DATABASE_URL` | Cadena de conexión PostgreSQL |
| `JWT_ACCESS_SECRET` / `JWT_REFRESH_SECRET` | Secretos para firmar los tokens |
| `STORAGE_ROOT` | Carpeta de archivos (PDFs, comprobantes, firmas, logos) |
| `ADMIN_EMAIL` / `ADMIN_PASSWORD` | Administrador que crea el seed |
| `CORS_ORIGIN` | Orígenes permitidos, separados por coma |
| `PORT` | Puerto HTTP (por defecto 3001) |
| `COOKIE_SECURE` | `true` en producción (HTTPS) |

## Scripts

```bash
npm run build            # compila a dist/
npm run start:prod       # node dist/main
npm run prisma:migrate   # prisma migrate dev
npm run seed             # crea el admin por defecto
```

## Docker

```bash
docker build -t planilla-api .
```

Al arrancar, el contenedor ejecuta `docker-entrypoint.sh`: aplica `prisma migrate deploy` (con reintentos mientras espera a PostgreSQL), corre el seed y luego `node dist/main.js`.

## Modelo de datos y roles

- Entidades: `User`, `Empresa`, `Area`, `PartidaContable`, `MovilidadPartida`, `Counter`, `Planilla`, `PlanillaLinea`, `Comprobante`, `RefreshToken`. El diagrama ER está en [planilla-docs](https://github.com/djfernandez/planilla-docs/blob/main/modelo-datos.md).
- Roles: `ADMIN` tiene acceso total. `USUARIO` registra y consulta sus planillas. El **aprobador de área** (`Area.approverId`) da el V°B° de su área.

## Seguridad

- Cambia `JWT_*_SECRET` y `ADMIN_PASSWORD` en cualquier entorno real. En Azure los genera Terraform y los guarda en Key Vault.
- `STORAGE_ROOT` no debe exponerse públicamente.
- No subas `.env` ni credenciales al repositorio.
