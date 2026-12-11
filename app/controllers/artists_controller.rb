class ArtistsController < ApplicationController
  before_action :set_artist, only: [ :edit, :update, :destroy ]

  def index
    @artists = current_user.artists.includes(:songs).order(created_at: :desc)
  end

  def show
    @artist = current_user.artists.includes(songs: :setlist_items).find(params[:id])
    @songs = @artist.songs.sort_by { |song| song.created_at }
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

  def edit
  end

  def update
    if @artist.update(artist_params)
      redirect_to artist_path(@artist), notice: "アーティストを更新しました"
    else
      render :edit, status: :unprocessable_content
    end
  rescue ActiveRecord::RecordNotDestroyed
    redirect_to edit_artist_path(@artist), alert: "セットリストに曲が登録されているため削除できません。先にセットリストを編集してください", status: :see_other
  end

  def destroy
    if @artist.destroy
      redirect_to artists_path, notice: "アーティストを削除しました", status: :see_other
    else
      redirect_to artist_path(@artist), alert: "ライブ記録が存在するため、削除できません。先に同アーティストのライブ記録を削除してください", status: :see_other
    end
  end

  private

  def set_artist
    @artist = current_user.artists.find(params[:id])
  end

  def artist_params
    params.require(:artist).permit(:name, songs_attributes: [ :id, :title, :_destroy ])
  end
end
