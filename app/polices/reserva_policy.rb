class ReservaPolicy < ApplicationPolicy
  def index?
    user.present?
  end

  def show?
    user.present? && (user.admin? || record.user_id == user.id)
  end

  def create?
    user.present?
  end

  def confirmar?
    user&.admin?
  end

  def cancelar?
    user.present? && (user.admin? || record.user_id == user.id)
  end

  class Scope < Scope
    def resolve
      user.admin? ? scope.all : scope.where(user_id: user.id)
    end
  end
end