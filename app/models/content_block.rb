class ContentBlock < ApplicationRecord
  attribute :metadata, :json, default: -> { {} }

  belongs_to :page
  has_one :image_attachment, -> { active }, dependent: :nullify

  enum :block_type, { paragraph: 0, image: 1, separator: 2, table: 3, quote: 4 }, default: :paragraph, prefix: :block

  validates :position, numericality: { only_integer: true, greater_than: 0 }
  validates :position, uniqueness: { scope: :page_id }

  def textual_block?
    block_paragraph? || block_quote?
  end
end
