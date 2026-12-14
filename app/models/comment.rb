class Comment < ApplicationRecord
  MAX_LENGTH = 2000

  belongs_to :problem
  belongs_to :user
  belongs_to :parent, class_name: "Comment", optional: true
  has_many :replies, class_name: "Comment", foreign_key: :parent_id, inverse_of: :parent

  normalizes :body, with: ->(text) { text.strip }

  validates :body, presence: true, length: { maximum: MAX_LENGTH, allow_blank: true }
  validate :parent_on_same_problem

  # Stored once, at creation: a comment never changes, so its depth cannot drift.
  before_create { self.depth = parent ? parent.depth + 1 : 0 }

  private
    # A missing parent is refused like one from another problem: the reply is
    # never turned into a root comment, and the message reveals nothing.
    def parent_on_same_problem
      return if parent_id.nil?

      errors.add(:parent, :other_problem) if parent.nil? || parent.problem_id != problem_id
    end
end
