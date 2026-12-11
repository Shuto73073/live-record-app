class AnalyticsController < ApplicationController
  def index
    @artist_ranking = current_user.artist_ranking
    @song_ranking = current_user.song_ranking
  end
end
