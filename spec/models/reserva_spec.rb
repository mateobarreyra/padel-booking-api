require "rails_helper"

RSpec.describe Reserva, type: :model do
  let(:user) { User.create!(nombre: "Test", email: "fsm@test.com", password: "Password123!") }
  let(:cancha) { Cancha.create!(nombre: "Cancha FSM", superficie: "cemento", precio_hora: 20_000.0) }
  let(:reserva) do
    described_class.create!(
      user: user,
      cancha: cancha,
      inicio_at: Time.zone.parse("2026-12-25 10:00:00"),
      fin_at: Time.zone.parse("2026-12-25 11:00:00"),
      monto_total: 20_000.0,
      iva: 3_471.07
    )
  end

  it "transiciona correctamente de pendiente -> confirmado -> cancelado" do
    expect(reserva).to be_pendiente
    reserva.confirmar!
    expect(reserva).to be_confirmado
    reserva.cancelar!
    expect(reserva).to be_cancelado
  end

  it "impide confirmar una reserva previamente cancelada (AASM::InvalidTransition)" do
    reserva.cancelar!
    expect { reserva.confirmar! }.to raise_error(AASM::InvalidTransition)
  end
end