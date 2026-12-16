## Capítulo 5: Reportes Financieros Mensuales, Exportación PDF (`Prawn`), CSV y Contrato OpenAPI 3.0

En esta quinta etapa se incorporó el módulo de cierre financiero mensual para el rol `admin`, la exportación multi-formato (`JSON`, `CSV` y `PDF`) y la documentación formal del contrato de la API mediante **OpenAPI 3.0**.

### 1. Arquitectura de Reportes y Exportación

* **Agregación Financiera (`Reportes::FacturacionMensualService`):** Filtra exclusivamente las reservas en estado `confirmado` dentro del período solicitado (`anio`, `mes`) y calcula en `BigDecimal` el total bruto, el IVA discriminado (21%) y el neto gravado, tanto a nivel global como desglosado por cancha y detalle por turno.
* **Exportador CSV (`Reportes::ExportadorCsvService`):** Genera un archivo `.csv` descargable (`text/csv; charset=utf-8`) con el detalle línea por línea y la fila de totales del período.
* **Exportador PDF (`Reportes::ExportadorPdfService` + `prawn` / `prawn-table`):** Construye un comprobante A4 descargable (`application/pdf`) con el resumen ejecutivo de totales y una tabla con el desglose por cancha lista para auditoría.
* **Contrato OpenAPI 3.0 (`public/openapi.yaml` + `Api::V1::DocsController`):** Especificación estándar de los endpoints, esquemas de autenticación `BearerAuth` (JWT), parámetros de consulta, cabeceras de idempotencia y códigos de estado HTTP.

### 2. Endpoints Implementados (Capítulo 5)

| Método | Ruta | Acceso | Descripción |
| :--- | :--- | :--- | :--- |
| `GET` | `/api/v1/reportes/facturacion` | Solo `admin` | Genera el cierre financiero mensual para `?anio=YYYY&mes=MM&formato=json\|csv\|pdf` (`403 Forbidden` si es `jugador`, `422` si el período es inválido). |
| `GET` | `/api/v1/docs` | Público | Sirve la especificación `public/openapi.yaml` (`application/yaml`). |

### 3. Estructura Agregada y Pruebas (RSpec)

```text
app/
├── controllers/api/v1/
│   ├── docs_controller.rb                        # Entrega del contrato OpenAPI 3.0
│   └── reportes_controller.rb                    # Endpoint de facturación multi-formato (solo admin)
└── services/reportes/
    ├── exportador_csv_service.rb                 # Generación de reportes CSV
    ├── exportador_pdf_service.rb                 # Generación de comprobantes PDF con Prawn
    └── facturacion_mensual_service.rb            # Agregación financiera mensual en BigDecimal

public/
└── openapi.yaml                                  # Especificación formal OpenAPI 3.0.3

spec/
└── requests/api/v1/
    └── reportes_spec.rb                          # Specs HTTP para JSON, CSV, PDF y control RBAC (403)