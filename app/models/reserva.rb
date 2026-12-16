class Reserva < ApplicationRecord
  ESTADOS = %w[pendiente confirmado cancelado].freeze

  belongs_to :cancha
  belongs_to :user

  validates :inicio_at, :fin_at, presence: true
  validates :estado, inclusion: { in: ESTADOS }
  validates :monto_total, numericality: { greater_than: 0 }
  validates :iva, numericality: { greater_than_or_equal_to: 0 }
  validate :fin_posterior_a_inicio

  private

  def fin_posterior_a_inicio
    return if inicio_at.blank? || fin_at.blank?

    errors.add(:fin_at, "debe ser posterior a inicio_at") if fin_at <= inicio_at
  end
end