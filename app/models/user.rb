class User < ApplicationRecord
  has_secure_password
  has_many :sessions, dependent: :destroy

  normalizes :email_address, with: ->(e) { e.strip.downcase }

  validates :email_address, presence: true,
                            format: { with: URI::MailTo::EMAIL_REGEXP, allow_blank: true },
                            uniqueness: true
  validates :password, length: { minimum: 12 }, allow_nil: true
  validates :password_confirmation, presence: true, if: -> { password.present? }
end
