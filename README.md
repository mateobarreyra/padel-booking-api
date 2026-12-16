---

## Capítulo 3: Capa de Aplicación (Service Objects), Concurrencia (`with_lock`), Idempotencia y Cálculo Decimal

En esta tercera etapa se encapsuló la lógica transaccional de reservas en un *Service Object* dedicado (`Reservas::CrearReservaService`), protegiendo la integridad ante peticiones concurrentes y reintentos de red.

### 1. Patrones Arquitectónicos Implementados

* **Controladores Delgados + Service Objects (`Reservas::CrearReservaService`):** El controlador `Api::V1::ReservasController` se limita a autenticar, autorizar con Pundit, parsear parámetros HTTP y delegar la ejecución al servicio, que devuelve un objeto resultado estructurado (`Result`).
* **Control de Concurrencia Pesimista (`with_lock`):** Antes de verificar disponibilidad e insertar un turno, el servicio ejecuta `cancha.with_lock` (`SELECT * FROM canchas WHERE id = ? FOR UPDATE` en PostgreSQL). Esto serializa las reservas concurrentes sobre una misma cancha, impidiendo solapamientos de rangos horarios (`inicio_at < fin_solicitado AND fin_at > inicio_solicitado`) y respaldando el índice único parcial de la base de datos.
* **Idempotencia en Operaciones `POST` (`Idempotency-Key`):** Si el cliente envía la cabecera `Idempotency-Key` y reintenta la petición tras un corte de red, el servicio detecta la clave registrada y retorna la reserva original (`200 OK`) sin duplicar turnos ni cobros.
* **Aritmética Decimal Exacta (`BigDecimal`):** El cálculo tarifario (`precio_hora * duracion_horas`) y la discriminación impositiva (`neto = monto_total / 1.21`, `iva = monto_total - neto`) operan exclusivamente con `BigDecimal` redondeado a 2 decimales (`.round(2)`).
* **Serialización Explícita (`ReservaSerializer`):** Desacopla el esquema interno de ActiveRecord del contrato JSON público, exponiendo importe total, neto gravado, IVA y datos embebidos de cancha y jugador.

### 2. Endpoints Implementados (Capítulo 3)

| Método | Ruta | Acceso | Descripción |
| :--- | :--- | :--- | :--- |
| `GET` | `/api/v1/reservas` | Autenticado | Lista las reservas del usuario (`jugador`) o todas las del club (`admin`). |
| `GET` | `/api/v1/reservas/:id` | Autenticado | Devuelve el detalle de una reserva si pertenece al usuario o si es `admin`. |
| `POST` | `/api/v1/reservas` | Autenticado | Crea una reserva con bloqueo pesimista e idempotencia (`201 Created`, `200 OK` idempotente, `409 Conflict` si el horario está ocupado). |

### 3. Estructura Agregada y Pruebas de Concurrencia (RSpec)

```text
app/
├── controllers/api/v1/
│   └── reservas_controller.rb                    # Endpoints index, show y create
├── serializers/
│   └── reserva_serializer.rb                     # Contrato de salida JSON para reservas
└── services/reservas/
    └── crear_reserva_service.rb                  # Transacción ACID, with_lock, idempotencia e IVA

spec/
├── requests/api/v1/
│   └── reservas_spec.rb                          # Specs HTTP de creación, idempotencia (200) y conflicto (409)
└── services/reservas/
    └── crear_reserva_service_spec.rb             # Specs unitarios de BigDecimal y test multi-hilo (Thread.new)