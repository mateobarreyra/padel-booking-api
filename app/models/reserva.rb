class Reserva < ApplicationRecord
  include AASM

  ESTADOS = %w[pendiente confirmado cancelado].freeze

  belongs_to :cancha
  belongs_to :user

  validates :inicio_at, :fin_at, presence: true
  validates :estado, inclusion: { in: ESTADOS }
  validates :monto_total, numericality: { greater_than: 0 }
  validates :iva, numericality: { greater_than_or_equal_to: 0 }
  validate :fin_posterior_a_inicio

  scope :por_estado, ->(estado) { where(estado: estado) if estado.present? }
  scope :desde, ->(fecha) { where("inicio_at >= ?", fecha) if fecha.present? }
  scope :hasta, ->(fecha) { where("inicio_at <= ?", fecha) if fecha.present? }

  aasm column: :estado do
    state :pendiente, initial: true
    state :confirmado
    state :cancelado

    event :confirmar do
      transitions from: :pendiente, to: :confirmado
    end

    event :cancelar do
      transitions from: [:pendiente, :confirmado], to: :cancelado
    end
  end

  private

  def fin_posterior_a_inicio
    return if inicio_at.blank? || fin_at.blank?

    errors.add(:fin_at, "debe ser posterior a inicio_at") if fin_at <= inicio_at
  end
end