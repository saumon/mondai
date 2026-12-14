# Application-wide settings, kept in a single row: use Setting.instance.
class Setting < ApplicationRecord
  # Letters, digits and hyphens in each label, at least one dot, a letter-only extension.
  DOMAIN_FORMAT = /\A(?:[a-z0-9](?:[a-z0-9-]{0,61}[a-z0-9])?\.)+[a-z]{2,}\z/

  before_validation :normalize_allowed_domains
  validate :allowed_domains_are_domains

  def self.instance
    first || create!
  end

  # The domains as shown in the settings form: one per line.
  def allowed_domains_text
    allowed_domains.join("\n")
  end

  # Accepts domains separated by new lines, commas, semicolons or spaces.
  def allowed_domains_text=(text)
    self.allowed_domains = text.to_s.split(/[\s,;]+/)
  end

  # True when sign-up is not restricted, or the address has exactly one of the
  # allowed domains (sub-domains do not match).
  def allows_sign_up_from?(email_address)
    return true unless signup_restricted?

    allowed_domains.include?(email_address.to_s.rpartition("@").last.downcase)
  end

  # Restriction on with no domain: nobody but the very first account can sign up.
  def closed?
    signup_restricted? && allowed_domains.empty?
  end

  private
    def normalize_allowed_domains
      self.allowed_domains = Array(allowed_domains).map { |domain| domain.to_s.strip.downcase }.reject(&:blank?).uniq
    end

    def allowed_domains_are_domains
      invalid = allowed_domains.grep_v(DOMAIN_FORMAT)
      errors.add(:allowed_domains, :invalid_domains, domains: invalid.join(", ")) if invalid.any?
    end
end
