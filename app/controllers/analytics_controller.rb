class AnalyticsController < ApplicationController
  def index
    @artist_ranking = current_user.artist_ranking

    @artists = current_user.artists.order(created_at: :asc)
    if params[:artist_id].present?
      @artist = current_user.artists.find(params[:artist_id])
    end
    @song_ranking = current_user.song_ranking(@artist)

    @artists_by_complete_rate = current_user.artists_by_complete_rate
  end
end
