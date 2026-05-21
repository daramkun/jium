class Tag < ApplicationRecord
  has_many :work_tags, dependent: :destroy
  has_many :works, through: :work_tags

  before_validation :normalize_names

  validates :name, presence: true, length: { maximum: 80 }
  validates :normalized_name, presence: true, uniqueness: true

  def self.normalize_name(name)
    name.to_s.strip.gsub(/\s+/, " ").downcase
  end

  private

  def normalize_names
    self.name = name.to_s.strip.gsub(/\s+/, " ")
    self.normalized_name = self.class.normalize_name(name)
  end
end
