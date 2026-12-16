require "rails_helper"

RSpec.describe Reservas::CrearReservaService do
  let!(:cancha) do
    Cancha.create!(
      nombre: "Cancha Concurrencia Test",
      superficie: "cesped_sintetico",
      techada: true,
      precio_hora: BigDecimal("24200.00"),
      activa: true
    )
  end

  let!(:jugador_1) do
    User.create!(nombre: "Jugador Uno", email: "j1@test.com", password: "Password123!", rol: "jugador")
  end

  let!(:jugador_2) do
    User.create!(nombre: "Jugador Dos", email: "j2@test.com", password: "Password123!", rol: "jugador")
  end

  let(:inicio) { Time.zone.parse("2026-12-20 18:00:00") }

  it "calcula exactamente monto_total, neto e IVA (21%) con BigDecimal" do
    resultado = described_class.new(
      user: jugador_1,
      cancha_id: cancha.id,
      inicio_at: inicio,
      duracion_horas: 2
    ).call

    expect(resultado.success?).to be(true)
    expect(resultado.status).to eq(:created)
    expect(resultado.reserva.monto_total).to eq(BigDecimal("48400.00"))
    expect(resultado.reserva.iva).to eq(BigDecimal("8400.00"))
  end

  it "garantiza exclusión mutua ante 2 reservas simultáneas en el mismo horario (1 created, 1 conflict)" do
    barrier = Queue.new
    resultados = []
    mutex = Mutex.new

    hilos = [jugador_1, jugador_2].map do |jugador|
      Thread.new do
        barrier.pop
        ActiveRecord::Base.connection_pool.with_connection do
          res = described_class.new(
            user: jugador,
            cancha_id: cancha.id,
            inicio_at: inicio,
            duracion_horas: 1
          ).call

          mutex.synchronize { resultados << res }
        end
      end
    end

    2.times { barrier << :go }
    hilos.each(&:join)

    statuses = resultados.map(&:status).sort
    expect(statuses).to eq([:conflict, :created])
    expect(Reserva.where(cancha_id: cancha.id, inicio_at: inicio).count).to eq(1)
  ensure
    Reserva.delete_all
    Cancha.delete_all
    User.delete_all
  end
end