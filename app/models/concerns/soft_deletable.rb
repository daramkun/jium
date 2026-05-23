module SoftDeletable
  extend ActiveSupport::Concern

  included do
    scope :active, -> { where(deleted_at: nil) }
    scope :deleted, -> { where.not(deleted_at: nil) }
  end

  def soft_delete!(deleted_time = Time.current)
    update!(deleted_at: deleted_time)
  end

  def deleted?
    deleted_at.present?
  end
end
