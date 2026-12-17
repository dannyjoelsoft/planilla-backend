# planilla-backend

API REST de **Planilla Web**, el sistema interno de planillas de movilidad. Construida con NestJS + Prisma + Microsoft SQL Server.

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
| Base de datos | Microsoft SQL Server 2022 / Azure SQL Database |
| Archivos | Filesystem en `STORAGE_ROOT` (local o Azure Files montado en `/data/storage` en Azure Container Apps) |

## Desarrollo local

Requisitos: Node.js 20+ y un SQL Server accesible. Para levantar la base de datos localmente con Docker:
```bash
docker run -e "ACCEPT_EULA=Y" -e "MSSQL_SA_PASSWORD=YourPassword123!" -p 1433:1433 --name sqlserver -d mcr.microsoft.com/mssql/server:2022-latest
```

```bash
cp .env.example .env
npm install
npm run prisma:generate
npx prisma migrate deploy
npm run seed
npm run start:dev
```

La API queda en `http://localhost:3001/api/v1` y el health check en `GET /api/v1/health`.

## Variables de entorno

| Variable | Descripción |
|----------|-------------|
| `DATABASE_URL` | Cadena de conexión SQL Server (`sqlserver://HOST:PORT;database=...`) |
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
npm run prisma:generate  # genera el cliente de Prisma
npm run seed             # crea el admin por defecto
```

## Docker

```bash
docker build -t planilla-api .
```

Al arrancar, el contenedor ejecuta `docker-entrypoint.sh`: aplica `./node_modules/.bin/prisma migrate deploy` (con reintentos mientras espera a SQL Server), corre el seed y luego `exec node dist/main.js`.

## CI/CD (GitHub Actions -> ACR y Container Apps)

El workflow [.github/workflows/docker-acr.yml](.github/workflows/docker-acr.yml) compila la imagen multi-stage (`linux/amd64`), la publica en el Azure Container Registry configurado en `planilla-terraform/bootstrap/` y actualiza el Container App correspondiente:

| Evento | Imagen en ACR | Tags | Despliegue en ACA |
|---|---|---|---|
| `pull_request` -> `main` | Solo validación de build (`push: false`) | — | No |
| `push` -> `main` | `acrplanillawestcentralus.azurecr.io/planilla-api-dev` | `latest`, `sha-<7>` | Sí (`ca-planilla-api-dev`) |
| `workflow_dispatch` | `acrplanillawestcentralus.azurecr.io/planilla-api-<env>` (`dev`, `qa`, `prd`) | `latest`, `sha-<7>` + `tag` opcional | Opcional (`desplegar: true` por defecto) |

### Configuración requerida en GitHub y Azure
- **Secreto requerido:** `AZURE_CREDENTIALS_PLANILLA` en **Settings -> Secrets and variables -> Actions** (mismo JSON del Service Principal usado en `planilla-terraform`, con rol **`AcrPush`** sobre `acrplanillawestcentralus` y **`Contributor`** sobre `rg-planilla-westcentralus`).
- **Variables opcionales:** `ACR_NAME` (por defecto `acrplanillawestcentralus`) y `AZURE_RESOURCE_GROUP` (por defecto `rg-planilla-westcentralus`).
- **Prerrequisito:** para el despliegue automático (`desplegar: true`), `bootstrap/` y `envs/<env>/` deben haber sido aplicados previamente en Azure. Si solo deseas subir la imagen antes de aplicar Terraform, ejecuta el workflow manualmente con `desplegar` desmarcado.

## Almacenamiento de archivos (`STORAGE_ROOT`)

Todos los archivos binarios se gestionan mediante `StorageService` bajo `STORAGE_ROOT` (en Azure Container Apps apunta al volumen Azure Files `storage` montado en `/data/storage`):

| Carpeta | Contenido |
|---|---|
| `planillas/{userId}/{serie}-{numero}.pdf` | PDFs generados de cada planilla de movilidad |
| `comprobantes/{userId}/{serie}-{numero}/...` | Comprobantes adjuntos a planillas pagadas |
| `firmas/{userId}.png` | Rúbricas digitales de los usuarios |
| `consentimientos/{userId}.pdf` | PDFs de consentimiento de firma electrónica |
| `logos/{empresaId}.{ext}` | Logos de empresas (PNG, JPG o WEBP) |

## Modelo de datos y roles

- Entidades: `User`, `Empresa`, `Area`, `PartidaContable`, `MovilidadPartida`, `Counter`, `Planilla`, `PlanillaLinea`, `Comprobante`, `RefreshToken`.
- Roles: `ADMIN` tiene acceso total. `USUARIO` registra y consulta sus planillas. El **aprobador de área** (`Area.approverId`) da el V°B° de su área.

## Seguridad

- Cambia `JWT_*_SECRET` y `ADMIN_PASSWORD` en cualquier entorno real. En Azure los genera Terraform y los guarda en Key Vault.
- `STORAGE_ROOT` no debe exponerse públicamente.
- No subas `.env` ni credenciales al repositorio.
