class User < ApplicationRecord
  has_secure_password

  ROLES = %w[jugador admin].freeze

  has_many :reservas, dependent: :restrict_with_error

  validates :nombre, presence: true
  validates :email, presence: true,
                    uniqueness: { case_sensitive: false },
                    format: { with: URI::MailTo::EMAIL_REGEXP }
  validates :rol, inclusion: { in: ROLES }

  before_save { self.email = email.downcase.strip }

  def admin?
    rol == "admin"
  end
end