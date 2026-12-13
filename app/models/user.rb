class User < ApplicationRecord
  has_secure_password
  has_many :sessions, dependent: :destroy
  has_many :problems, dependent: :destroy
  has_many :votes, dependent: :destroy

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
end
