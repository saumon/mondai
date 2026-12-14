class User < ApplicationRecord
  has_secure_password
  has_many :sessions, dependent: :destroy
  has_many :problems, dependent: :destroy
  has_many :votes, dependent: :destroy
  # No `dependent`: deleting a comment would orphan the replies of others.
  # Accounts are never deleted; the foreign key refuses it if one ever is.
  has_many :comments

  normalizes :email_address, with: ->(e) { e.strip.downcase }
  normalizes :pseudo, with: ->(p) { p.strip }

  validates :email_address, presence: true,
                            format: { with: URI::MailTo::EMAIL_REGEXP, allow_blank: true },
                            uniqueness: true
  validates :pseudo, presence: true,
                     length: { in: 3..20, allow_blank: true },
                     format: { with: /\A[A-Za-z0-9_-]+\z/, allow_blank: true },
                     uniqueness: { case_sensitive: false }
  validates :password, length: { minimum: 12 }, allow_nil: true
  validates :password_confirmation, presence: true, if: -> { password.present? }

  # Creates an account from the sign-up form. The account is an administrator
  # only when no other account exists yet. SQLite transactions start IMMEDIATE,
  # so two simultaneous first sign-ups are serialized: only one becomes admin.
  # When sign-up is restricted to some email domains, every account but the very
  # first one must have an allowed domain (the first one is always accepted, so
  # the application always gets its administrator).
  # Returns the user, persisted or not.
  def self.sign_up(attributes)
    transaction do
      new(attributes).tap do |user|
        user.admin = none?
        if user.admin? || Setting.instance.allows_sign_up_from?(user.email_address)
          user.save
        else
          user.valid?
          user.errors.add(:base, :domain_not_allowed) if user.email_address.present?
        end
      end
    end
  end
end
