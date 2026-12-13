class Vote < ApplicationRecord
  VALUES = [ 1, -1 ].freeze

  belongs_to :user
  belongs_to :problem

  validates :value, inclusion: { in: VALUES }
  validates :problem_id, uniqueness: { scope: :user_id }
  validate :not_on_own_problem

  private
    def not_on_own_problem
      errors.add(:base, :own_problem) if problem && problem.user_id == user_id
    end
end
