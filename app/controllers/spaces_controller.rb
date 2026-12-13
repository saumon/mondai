class SpacesController < ApplicationController
  def show
    @user = Current.session.user
  end
end
