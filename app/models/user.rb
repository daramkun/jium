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
  has_many :recommendations, dependent: :destroy
  has_many :received_recommendations, as: :recommendable, class_name: "Recommendation", dependent: :destroy

  has_secure_password validations: false

  enum :role, { user: 0, admin: 1 }, default: :user
  enum :suspension_status, { unsuspended: 0, temporarily_suspended: 1, permanently_suspended: 2 }, default: :unsuspended, prefix: :suspension

  before_validation :normalize_email
  before_validation :normalize_display_name
  before_validation :set_slug
  before_validation :apply_environment_admin_role

  RESERVED_SLUGS = %w[
    admin authors explore image_attachments reader registration session settings up work_favorites works
  ].freeze

  validates :email, presence: true, format: { with: URI::MailTo::EMAIL_REGEXP }
  validates :email, uniqueness: { case_sensitive: false }
  validates :display_name, presence: true, length: { maximum: 80 }
  validates :slug, presence: true,
    uniqueness: { case_sensitive: false },
    format: { with: /\A[a-z0-9][a-z0-9_-]*\z/ },
    exclusion: { in: RESERVED_SLUGS }
  validates :preferred_locale, inclusion: { in: I18n.available_locales.map(&:to_s) }, allow_blank: true
  validates :preferred_theme, inclusion: { in: %w[system light dark] }
  validates :password, length: { minimum: 8 }, allow_nil: true
  validates :password, confirmation: true
  validates :password_digest, presence: true, unless: :external_provider_account?
  validates :provider_uid, presence: true, if: :provider?
  validates :provider, presence: true, if: :provider_uid?
  validates :suspension_reason, length: { maximum: 1_000 }
  validates :suspended_until, presence: true, if: :suspension_temporarily_suspended?

  scope :not_currently_suspended, -> {
    where(users: { suspension_status: suspension_statuses[:unsuspended] })
      .or(where(users: { suspension_status: suspension_statuses[:temporarily_suspended] }).where("users.suspended_until <= ?", Time.current))
  }

  def self.authenticate_by_email(email, password)
    normalized_email = email.to_s.strip.downcase
    user = find_by("lower(email) = ?", normalized_email)

    user&.authenticate(password)
  end

  def to_param
    slug
  end

  def admin?
    super || environment_admin?
  end

  def environment_admin?
    AdminAccountPolicy.admin_email?(email)
  end

  def currently_suspended?
    suspension_permanently_suspended? || (suspension_temporarily_suspended? && suspended_until.future?)
  end

  private

  def normalize_email
    self.email = email.to_s.strip.downcase
  end

  def normalize_display_name
    self.display_name = display_name.to_s.strip
  end

  def set_slug
    self.slug = unique_generated_slug if slug.blank?
    self.slug = slug.to_s.strip.downcase
  end

  def generated_slug
    email.to_s.split("@").first.to_s.gsub(/[^a-zA-Z0-9_-]+/, "-").gsub(/\A-+|-+\z/, "").presence || "user"
  end

  def unique_generated_slug
    base_slug = generated_slug.downcase
    base_slug = "#{base_slug}-user" if RESERVED_SLUGS.include?(base_slug)
    candidate = base_slug
    suffix = 2

    while self.class.where.not(id:).exists?(slug: candidate)
      candidate = "#{base_slug}-#{suffix}"
      suffix += 1
    end

    candidate
  end

  def apply_environment_admin_role
    return if role == "admin"

    self.role = :admin if AdminAccountPolicy.admin_email?(email)
  end

  def external_provider_account?
    provider.present? && provider_uid.present?
  end
end
