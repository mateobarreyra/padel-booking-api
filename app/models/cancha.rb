class Cancha < ApplicationRecord
  SUPERFICIES = %w[cesped_sintetico cemento].freeze

  has_many :reservas, dependent: :restrict_with_error

  validates :nombre, presence: true, uniqueness: { case_sensitive: false }
  validates :superficie, inclusion: { in: SUPERFICIES }
  validates :precio_hora, numericality: { greater_than: 0 }

  scope :activas, -> { where(activa: true) }
end