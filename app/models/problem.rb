class Problem < ApplicationRecord
  # Order of this list is the order shown in the publication form.
  CATEGORIES = %w[
    organization communication workload resources premises
    health_safety training compensation other
  ].freeze

  belongs_to :user
  has_many :votes, dependent: :destroy

  enum :category, CATEGORIES.index_by(&:itself), validate: true

  normalizes :title, :description, with: ->(text) { text.strip }

  validates :title, presence: true, length: { in: 5..120, allow_blank: true }
  validates :description, presence: true, length: { in: 10..5000, allow_blank: true }
  validates :anonymous, inclusion: { in: [ true, false ] }

  # Adds `score`, `upvotes_count` and `downvotes_count`, computed from the votes
  # on every read so they can never drift from the votes themselves.
  scope :with_scores, -> {
    left_joins(:votes)
      .select("problems.*",
              "COALESCE(SUM(votes.value), 0) AS score",
              "COUNT(CASE WHEN votes.value = 1 THEN 1 END) AS upvotes_count",
              "COUNT(CASE WHEN votes.value = -1 THEN 1 END) AS downvotes_count")
      .group("problems.id")
  }
  scope :top, -> { with_scores.order("score DESC", created_at: :desc, id: :desc) }
  scope :recent, -> { with_scores.order(created_at: :desc, id: :desc) }

  def authored_by?(user)
    user_id == user&.id
  end
end
