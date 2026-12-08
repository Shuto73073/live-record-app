class ArtistsController < ApplicationController
  def index
    @artists = current_user.artists.includes(:songs).order(created_at: :desc)
  end

  def show
    @artist = current_user.artists.find(params[:id])
    @songs = @artist.songs.order(created_at: :asc)
  end

  def new
    @artist = Artist.new
    @artist.songs.build
  end

  def create
    @artist = current_user.artists.build(artist_params)
    if @artist.save
      redirect_to artists_path, notice: "アーティストを登録しました"
    else
      render :new, status: :unprocessable_content
    end
  end

  private

  def artist_params
    params.require(:artist).permit(:name, songs_attributes: [ :title ])
  end
end
