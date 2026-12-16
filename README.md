# Padel Booking API (`padel-booking-api`)

API RESTful desarrollada en **Ruby on Rails (`--api`)** y **PostgreSQL** para la gestión integral de reservas y turnos de canchas de pádel. El proyecto está diseñado con enfoque en integridad de datos ACID, prevención de concurrencia (*double booking*), precisión decimal financiera y arquitectura orientada a contratos.

---

## Stack Tecnológico

* **Lenguaje:** Ruby 3.2
* **Framework Web:** Ruby on Rails 6.1 (modo `--api`)
* **Base de Datos:** PostgreSQL 16 (ejecutado en contenedor Docker)
* **Seguridad de Credenciales:** `bcrypt` (`has_secure_password`)
* **Testing y Calidad de Código:** RSpec (`rspec-rails`), FactoryBot, RuboCop Rails

---

## Capítulo 1: Fundamentos, Modelado Relacional e Integridad de Datos

En esta primera etapa se estableció la base arquitectónica del proyecto, el esquema relacional normalizado en PostgreSQL y los invariantes de dominio en ActiveRecord.

### 1. Modelo Entidad-Relación (ER)

```text
+------------------+       1:N       +-----------------------+       N:1       +------------------+
|      users       |---------------->|       reservas        |<----------------|     canchas      |
+------------------+                 +-----------------------+                 +------------------+
| id (PK)          |                 | id (PK)               |                 | id (PK)          |
| nombre           |                 | cancha_id (FK)        |                 | nombre (UNIQUE)  |
| email (UNIQUE)   |                 | user_id (FK)          |                 | superficie       |
| password_digest  |                 | inicio_at             |                 | techada          |
| rol              |                 | fin_at                |                 | precio_hora      |
| created_at       |                 | estado                |                 | activa           |
| updated_at       |                 | monto_total           |                 | created_at       |
+------------------+                 | iva                   |                 | updated_at       |
                                     | idempotency_key       |                 +------------------+
                                     | created_at            |
                                     | updated_at            |
                                     +-----------------------+