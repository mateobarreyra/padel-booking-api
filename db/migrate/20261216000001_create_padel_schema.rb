class CreatePadelSchema < ActiveRecord::Migration[6.1]
  def change
    create_table :users do |t|
      t.string :nombre, null: false
      t.string :email, null: false
      t.string :password_digest, null: false
      t.string :rol, null: false, default: "jugador"

      t.timestamps
    end
    add_index :users, :email, unique: true
    add_check_constraint :users, "rol IN ('jugador', 'admin')", name: "chk_users_rol"

    create_table :canchas do |t|
      t.string :nombre, null: false
      t.string :superficie, null: false
      t.boolean :techada, null: false, default: false
      t.decimal :precio_hora, precision: 10, scale: 2, null: false
      t.boolean :activa, null: false, default: true

      t.timestamps
    end
    add_index :canchas, :nombre, unique: true
    add_check_constraint :canchas, "precio_hora > 0", name: "chk_canchas_precio_positivo"

    create_table :reservas do |t|
      t.references :cancha, null: false, foreign_key: true
      t.references :user, null: false, foreign_key: true
      t.datetime :inicio_at, null: false
      t.datetime :fin_at, null: false
      t.string :estado, null: false, default: "pendiente"
      t.decimal :monto_total, precision: 10, scale: 2, null: false
      t.decimal :iva, precision: 10, scale: 2, null: false
      t.string :idempotency_key

      t.timestamps
    end

    add_check_constraint :reservas, "fin_at > inicio_at", name: "chk_reservas_rango_horario"
    add_check_constraint :reservas, "monto_total > 0", name: "chk_reservas_monto_positivo"
    add_check_constraint :reservas, "estado IN ('pendiente', 'confirmado', 'cancelado')", name: "chk_reservas_estado"

    add_index :reservas, [:cancha_id, :inicio_at],
              unique: true,
              where: "estado IN ('pendiente', 'confirmado')",
              name: "idx_reservas_cancha_horario_activo"

    add_index :reservas, :idempotency_key,
              unique: true,
              where: "idempotency_key IS NOT NULL",
              name: "idx_reservas_idempotency_key"
  end
end