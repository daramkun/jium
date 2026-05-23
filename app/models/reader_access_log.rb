class ReaderAccessLog < ApplicationRecord
  belongs_to :user, optional: true
  belongs_to :work
  belongs_to :page, optional: true

  validates :accessed_at, presence: true
end
