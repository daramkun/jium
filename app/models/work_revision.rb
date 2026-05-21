class WorkRevision < ApplicationRecord
  attribute :snapshot, :json, default: -> { {} }
  attribute :changed_fields, :json, default: -> { [] }

  belongs_to :work
  belongs_to :user

  validates :revision_number, numericality: { only_integer: true, greater_than: 0 }
  validates :revision_number, uniqueness: { scope: :work_id }
  validates :summary, presence: true, length: { maximum: 200 }
end
