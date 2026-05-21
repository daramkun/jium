class AdminAccountPolicy
  def self.admin_email?(email)
    normalized_email = email.to_s.strip.downcase
    return false if normalized_email.blank?

    admin_emails.include?(normalized_email)
  end

  def self.admin_emails
    ENV.fetch("JIUM_ADMIN_EMAILS", "")
      .split(",")
      .map { |email| email.strip.downcase }
      .reject(&:blank?)
      .to_set
  end
end
