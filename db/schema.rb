# This file is auto-generated from the current state of the database. Instead
# of editing this file, please use the migrations feature of Active Record to
# incrementally modify your database, and then regenerate this schema definition.
#
# This file is the source Rails uses to define your schema when running `bin/rails
# db:schema:load`. When creating a new database, `bin/rails db:schema:load` tends to
# be faster and is potentially less error prone than running all of your
# migrations from scratch. Old migrations may fail to apply correctly if those
# migrations use external dependencies or application code.
#
# It's strongly recommended that you check this file into your version control system.

ActiveRecord::Schema.define(version: 2026_12_16_000001) do

  # These are extensions that must be enabled in order to support this database
  enable_extension "plpgsql"

  create_table "canchas", force: :cascade do |t|
    t.string "nombre", null: false
    t.string "superficie", null: false
    t.boolean "techada", default: false, null: false
    t.decimal "precio_hora", precision: 10, scale: 2, null: false
    t.boolean "activa", default: true, null: false
    t.datetime "created_at", precision: 6, null: false
    t.datetime "updated_at", precision: 6, null: false
    t.index ["nombre"], name: "index_canchas_on_nombre", unique: true
    t.check_constraint "precio_hora > (0)::numeric", name: "chk_canchas_precio_positivo"
  end

  create_table "reservas", force: :cascade do |t|
    t.bigint "cancha_id", null: false
    t.bigint "user_id", null: false
    t.datetime "inicio_at", null: false
    t.datetime "fin_at", null: false
    t.string "estado", default: "pendiente", null: false
    t.decimal "monto_total", precision: 10, scale: 2, null: false
    t.decimal "iva", precision: 10, scale: 2, null: false
    t.string "idempotency_key"
    t.datetime "created_at", precision: 6, null: false
    t.datetime "updated_at", precision: 6, null: false
    t.index ["cancha_id", "inicio_at"], name: "idx_reservas_cancha_horario_activo", unique: true, where: "((estado)::text = ANY ((ARRAY['pendiente'::character varying, 'confirmado'::character varying])::text[]))"
    t.index ["cancha_id"], name: "index_reservas_on_cancha_id"
    t.index ["idempotency_key"], name: "idx_reservas_idempotency_key", unique: true, where: "(idempotency_key IS NOT NULL)"
    t.index ["user_id"], name: "index_reservas_on_user_id"
    t.check_constraint "(estado)::text = ANY ((ARRAY['pendiente'::character varying, 'confirmado'::character varying, 'cancelado'::character varying])::text[])", name: "chk_reservas_estado"
    t.check_constraint "fin_at > inicio_at", name: "chk_reservas_rango_horario"
    t.check_constraint "monto_total > (0)::numeric", name: "chk_reservas_monto_positivo"
  end

  create_table "users", force: :cascade do |t|
    t.string "nombre", null: false
    t.string "email", null: false
    t.string "password_digest", null: false
    t.string "rol", default: "jugador", null: false
    t.datetime "created_at", precision: 6, null: false
    t.datetime "updated_at", precision: 6, null: false
    t.index ["email"], name: "index_users_on_email", unique: true
    t.check_constraint "(rol)::text = ANY ((ARRAY['jugador'::character varying, 'admin'::character varying])::text[])", name: "chk_users_rol"
  end

  add_foreign_key "reservas", "canchas"
  add_foreign_key "reservas", "users"
end
