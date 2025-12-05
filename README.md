# Proxy Reverse - Orquestación de Servicios

Esta carpeta contiene la configuración de Docker Compose y Nginx para orquestar todos los microservicios del proyecto.

## 📁 Estructura

```
proxy-reverse/
├── docker-compose.yml    # Orquestación de todos los servicios
├── init-db.sql           # Script de inicialización de PostgreSQL
├── nginx/
│   └── nginx.conf        # Configuración del reverse proxy
└── README.md
```

## 🏗️ Arquitectura

```
                    ┌─────────────────┐
                    │     Cliente     │
                    └────────┬────────┘
                             │
                             ▼ :80
                    ┌─────────────────┐
                    │  Nginx Proxy    │
                    └────────┬────────┘
                             │
        ┌────────────────────┼────────────────────┐
        │                    │                    │
        ▼ :8080              ▼ :8081              ▼ :8082+
┌───────────────┐    ┌───────────────┐    ┌───────────────┐
│ branch-module │    │chatbot-module │    │  inv-<slug>   │
│   (API REST)  │    │   (Chatbot)   │    │  (Inventory)  │
└───────┬───────┘    └───────┬───────┘    └───────────────┘
        │                    │
        └────────┬───────────┘
                 │
                 ▼ :5432
        ┌─────────────────┐
        │   PostgreSQL    │
        │  (Base de datos)│
        └─────────────────┘
```

## 🚀 Comandos

### Levantar todos los servicios
```powershell
cd proxy-reverse
docker-compose up --build
```

### Levantar en segundo plano (detached)
```powershell
docker-compose up -d --build
```

### Ver logs de un servicio específico
```powershell
docker-compose logs -f branch-module
docker-compose logs -f chatbot-module
docker-compose logs -f nginx
```

### Detener todos los servicios
```powershell
docker-compose down
```

### Detener y eliminar volúmenes (⚠️ borra datos)
```powershell
docker-compose down -v
```

## 🔗 Endpoints disponibles (vía Nginx en puerto 80)

| Ruta | Servicio | Descripción |
|------|----------|-------------|
| `/api/branches/*` | branch-module | Gestión de sucursales |
| `/api/employees/*` | branch-module | Gestión de empleados |
| `/api/schedules/*` | branch-module | Horarios |
| `/api/phones/*` | branch-module | Teléfonos |
| `/api/images/*` | branch-module | Imágenes |
| `/api/assignments/*` | branch-module | Asignaciones |
| `/api/chatbot-query/*` | branch-module | Consultas del chatbot |
| `/api/chatbot/*` | chatbot-module | Interacción con chatbot |
| `/api/sessions/*` | chatbot-module | Sesiones de chat |
| `/api/auth/*` | branch-module | Autenticación |
| `/health` | nginx | Health check |

## 📦 Contenedores de Inventario Dinámicos

Cuando se crea una sucursal, se genera automáticamente un contenedor de inventario:
- **Nombre**: `inv-<slug>` (ej: `inv-sucursal-centro`)
- **Puerto**: Asignado dinámicamente desde 9000+
- **Red**: Conectado a `sucursales-net`

El frontend obtiene el puerto de inventario desde el campo `inventoryPort` del response de `/api/branches`.

## 🧪 Probar la configuración

```powershell
# Health check de nginx
Invoke-RestMethod -Uri "http://localhost/health"

# Listar sucursales
Invoke-RestMethod -Uri "http://localhost/api/branches" -Method GET

# Consultar productos (chatbot-query)
Invoke-RestMethod -Uri "http://localhost/api/chatbot-query/branches" -Method GET
```

## ⚙️ Variables de entorno

Los servicios usan las siguientes variables configuradas en `docker-compose.yml`:

### PostgreSQL
- `POSTGRES_USER`: postgres
- `POSTGRES_PASSWORD`: root
- `POSTGRES_DB`: sucursales

### branch-module
- `SPRING_DATASOURCE_URL`: jdbc:postgresql://postgres:5432/sucursales
- `DOCKER_HOST`: tcp://host.docker.internal:2375

### chatbot-module
- `SPRING_DATASOURCE_URL`: jdbc:postgresql://postgres:5432/chatbot
- `BRANCH_MODULE_URL`: http://branch-module:8080
