class Chapter < ApplicationRecord
  belongs_to :work
  has_many :pages, dependent: :destroy

  validates :title, presence: true, length: { maximum: 200 }
  validates :position, numericality: { only_integer: true, greater_than: 0 }
  validates :position, uniqueness: { scope: :work_id }
end
