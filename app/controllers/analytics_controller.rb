class AnalyticsController < ApplicationController
  def index
    @artist_ranking = current_user.artist_ranking
  end
end
