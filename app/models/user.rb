class User < ApplicationRecord
  has_many :works, -> { active }
  has_many :all_works, class_name: "Work", dependent: :destroy, inverse_of: :user
  has_many :image_attachments, dependent: :destroy
  has_many :work_revisions, dependent: :destroy
  has_many :reader_access_logs, dependent: :nullify
  has_many :sent_share_invitations, class_name: "ShareInvitation", foreign_key: :inviter_id, dependent: :destroy, inverse_of: :inviter
  has_many :received_share_invitations, class_name: "ShareInvitation", foreign_key: :invitee_id, dependent: :destroy, inverse_of: :invitee
  has_many :author_favorites, dependent: :destroy
  has_many :favorite_authors, through: :author_favorites, source: :author
  has_many :favorited_by_relationships, class_name: "AuthorFavorite", foreign_key: :author_id, dependent: :destroy, inverse_of: :author
  has_many :work_favorites, dependent: :destroy
  has_many :favorite_works, -> { active }, through: :work_favorites, source: :work

  has_secure_password validations: false

  enum :role, { user: 0, admin: 1 }, default: :user

  before_validation :normalize_email
  before_validation :normalize_display_name
  before_validation :apply_environment_admin_role

  validates :email, presence: true, format: { with: URI::MailTo::EMAIL_REGEXP }
  validates :email, uniqueness: { case_sensitive: false }
  validates :display_name, presence: true, length: { maximum: 80 }
  validates :preferred_locale, inclusion: { in: I18n.available_locales.map(&:to_s) }, allow_blank: true
  validates :preferred_theme, inclusion: { in: %w[system light dark] }
  validates :password, length: { minimum: 8 }, allow_nil: true
  validates :password, confirmation: true
  validates :password_digest, presence: true, unless: :external_provider_account?
  validates :provider_uid, presence: true, if: :provider?
  validates :provider, presence: true, if: :provider_uid?

  def self.authenticate_by_email(email, password)
    normalized_email = email.to_s.strip.downcase
    user = find_by("lower(email) = ?", normalized_email)

    user&.authenticate(password)
  end

  private

  def normalize_email
    self.email = email.to_s.strip.downcase
  end

  def normalize_display_name
    self.display_name = display_name.to_s.strip
  end

  def apply_environment_admin_role
    return if admin?

    self.role = :admin if AdminAccountPolicy.admin_email?(email)
  end

  def external_provider_account?
    provider.present? && provider_uid.present?
  end
end
