class PageView < ApplicationRecord
  belongs_to :page

  validates :ip_address, presence: true
  validates :viewed_at, presence: true
  validates :ip_address, uniqueness: { scope: :page_id }
end
