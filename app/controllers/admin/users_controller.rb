class Admin::UsersController < Admin::BaseController
  def index
    @users = User.left_joins(:problems)
                 .select("users.*, COUNT(problems.id) AS problems_count")
                 .group("users.id")
                 .order(:created_at, :id)
                 .load
  end
end
