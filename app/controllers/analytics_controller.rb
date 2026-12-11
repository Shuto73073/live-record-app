class AnalyticsController < ApplicationController
  def index
    @artist_ranking = current_user.artist_ranking
    @song_ranking = current_user.song_ranking
    @artists_by_complete_rate = current_user.artists_by_complete_rate
  end
end
