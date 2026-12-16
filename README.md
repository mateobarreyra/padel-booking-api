Capítulo 4: Máquina de Estados (AASM), Disponibilidad Horaria y Paginación (Pagy)
En esta cuarta etapa se modeló formalmente el ciclo de vida de cada reserva mediante una máquina de estados finitos, se incorporó la consulta de grilla horaria por cancha y se agregó soporte de filtrado y paginación en los listados.

1. Máquina de Estados Finitos (AASM)
El modelo Reserva integra AASM sobre la columna estado para garantizar transiciones determinísticas e impedir estados inconsistentes:

Plaintext
  [pendiente] ──── confirmar! (solo admin) ────> [confirmado]
       │                                                 │
       └────────── cancelar! (admin o dueño) ────────────┴──> [cancelado]
pendiente (estado inicial): Creado al registrar el turno; ocupa la franja horaria en el índice único parcial.

confirmado: Transición exclusiva del rol admin (PATCH /api/v1/reservas/:id/confirmar).

cancelado: Accesible para el admin o el jugador titular (PATCH /api/v1/reservas/:id/cancelar). Al pasar a cancelado, el índice único parcial de PostgreSQL libera automáticamente la franja horaria para nuevas reservas.

Cualquier transición inválida (como intentar confirmar una reserva previamente cancelada) dispara AASM::InvalidTransition y responde 422 Unprocessable Entity.

2. Consulta de Disponibilidad y Paginación
Grilla de Disponibilidad (Canchas::DisponibilidadService): Evalúa bloques horarios de 1 hora entre las 08:00 y las 23:00 para una fecha dada (YYYY-MM-DD), cruzando las reservas activas (pendiente y confirmado) en memoria sin consultas N+1.

Filtros Componibles y Paginación (Pagy): El listado GET /api/v1/reservas soporta filtrado opcional por estado, desde y hasta, paginando los resultados (page, items acotado entre 1 y 50) y devolviendo metadatos estructurados en meta (count, page, items, pages, prev, next).