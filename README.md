---

## Capítulo 2: Autenticación JWT, Control de Acceso (RBAC con Pundit) y Contratos HTTP

En esta segunda etapa se implementó la capa de seguridad *stateless* de la API, el control de permisos granular por rol y la estandarización de respuestas de error HTTP.

### 1. Arquitectura de Seguridad y Autorización

* **Autenticación Stateless (`JwtService` + `jwt`):** Emisión y verificación de tokens firmados con algoritmo `HS256` y expiración de 24 horas (`exp`), transportados mediante cabecera `Authorization: Bearer <token>`.
* **Autorización Basada en Roles (`Pundit`):** Separación explícita entre reglas de negocio y permisos de acceso mediante políticas (`ApplicationPolicy`, `CanchaPolicy`, `ReservaPolicy`) y scopes filtrados por rol (`policy_scope`):
  * **`jugador`:** Puede registrarse, consultar su perfil, listar canchas activas y gestionar únicamente sus propias reservas.
  * **`admin`:** Tiene visibilidad global sobre todas las canchas y reservas, y es el único rol habilitado para crear, editar o dar de baja lógica (`activa: false`) una cancha.
* **Manejo Centralizado de Excepciones (`ApplicationController`):** Captura global mediante `rescue_from` (`RecordNotFound`, `RecordInvalid`, `ParameterMissing`, `Pundit::NotAuthorizedError`) garantizando payloads JSON uniformes y códigos de estado HTTP semánticos (`400`, `401`, `403`, `404`, `422`).

### 2. Endpoints Implementados (Capítulo 2)

#### Autenticación (`/api/v1/auth`)

| Método | Ruta | Acceso | Descripción |
| :--- | :--- | :--- | :--- |
| `POST` | `/api/v1/auth/register` | Público | Registra un usuario con rol `jugador` y devuelve su token JWT (`201 Created`). |
| `POST` | `/api/v1/auth/login` | Público | Valida credenciales (`bcrypt`) y emite un token JWT (`200 OK` / `401 Unauthorized`). |
| `GET` | `/api/v1/auth/me` | Autenticado | Devuelve los datos del usuario asociado al token vigente (`200 OK`). |

#### Gestión de Canchas (`/api/v1/canchas`)

| Método | Ruta | Acceso | Descripción |
| :--- | :--- | :--- | :--- |
| `GET` | `/api/v1/canchas` | Autenticado | Lista canchas disponibles (solo activas para `jugador`; todas para `admin`). |
| `GET` | `/api/v1/canchas/:id` | Autenticado | Devuelve el detalle de una cancha específica. |
| `POST` | `/api/v1/canchas` | Solo `admin` | Crea una nueva cancha (`201 Created` / `403 Forbidden` si es `jugador`). |
| `PATCH` | `/api/v1/canchas/:id` | Solo `admin` | Actualiza superficie, estado o tarifa por hora (`precio_hora`). |
| `DELETE` | `/api/v1/canchas/:id` | Solo `admin` | Realiza baja lógica (`activa: false`) preservando el historial (`204 No Content`). |

### 3. Estructura Agregada y Pruebas (RSpec)

```text
app/
├── controllers/
│   ├── application_controller.rb                 # Autenticación Bearer, Pundit y rescue_from
│   └── api/v1/
│       ├── auth_controller.rb                    # Registro, login y perfil (/me)
│       └── canchas_controller.rb                 # CRUD de canchas protegido por RBAC
├── policies/
│   ├── application_policy.rb
│   ├── cancha_policy.rb                          # Reglas de acceso por rol sobre canchas
│   └── reserva_policy.rb                         # Reglas de acceso por rol sobre reservas
└── services/
    └── jwt_service.rb                            # Codificación y decodificación JWT (HS256)

spec/
└── requests/api/v1/
    ├── auth_spec.rb                              # Specs de registro, login, /me y 401
    └── canchas_spec.rb                           # Specs de autorización 201 (admin) vs 403 (jugador)