class ReservaSerializer
  def self.render(reserva)
    {
      id: reserva.id,
      estado: reserva.estado,
      inicio_at: reserva.inicio_at.iso8601,
      fin_at: reserva.fin_at.iso8601,
      monto_total: reserva.monto_total.to_f,
      iva: reserva.iva.to_f,
      neto: (reserva.monto_total - reserva.iva).round(2).to_f,
      idempotency_key: reserva.idempotency_key,
      cancha: {
        id: reserva.cancha.id,
        nombre: reserva.cancha.nombre,
        superficie: reserva.cancha.superficie,
        techada: reserva.cancha.techada
      },
      jugador: {
        id: reserva.user.id,
        nombre: reserva.user.nombre,
        email: reserva.user.email
      },
      created_at: reserva.created_at.iso8601
    }
  end

  def self.render_collection(reservas)
    reservas.map { |r| render(r) }
  end
end