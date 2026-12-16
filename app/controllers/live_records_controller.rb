class LiveRecordsController < ApplicationController
  before_action :set_artists, only: [ :new, :create, :edit, :update ]
  before_action :set_live_record, only: [ :show, :edit, :update, :destroy ]

  def index
    @artists = current_user.artists.order(created_at: :asc)
    @live_records = current_user.live_records.includes(:artist).order(event_date: :desc)

    if params[:artist_id].present?
      @artist = current_user.artists.find(params[:artist_id])
      @live_records = @live_records.where(artist: @artist)
    end

    if params[:keyword].present?
      keyword = "%#{params[:keyword]}%"
      @live_records = @live_records.left_joins(setlist_items: :song).where("artists.name ILIKE ? OR live_records.title ILIKE ? OR songs.title ILIKE ? OR live_records.place ILIKE ?", keyword, keyword, keyword, keyword).distinct
    end

    @pagy, @live_records = pagy(@live_records)
  end

  def show
    @setlist_items = @live_record.setlist_items.includes(:song).order(:position)
  end

  def new
    @live_record = LiveRecord.new
    @live_record.setlist_items.build
  end

  def create
    @live_record = LiveRecord.new(live_record_params)
    @live_record.artist = current_user.artists.find_by(id: params[:live_record][:artist_id])
    if @live_record.save
      redirect_to live_records_path, notice: "ライブ記録を登録しました"
    else
      flash.now[:alert] = "ライブ記録を登録できませんでした"
      render :new, status: :unprocessable_content
    end
  end

  def edit
  end

  def update
    @live_record.assign_attributes(live_record_params)
    @live_record.artist = current_user.artists.find_by(id: params[:live_record][:artist_id])
    if @live_record.save
      redirect_to live_record_path(@live_record), notice: "ライブ記録を更新しました"
    else
      flash.now[:alert] = "ライブ記録を更新できませんでした"
      render :edit, status: :unprocessable_content
    end
  end

  def destroy
    @live_record.destroy
    redirect_to live_records_path, notice: "ライブ記録を削除しました", status: :see_other
  end

  private

  def set_artists
    @artists = current_user.artists.includes(:songs).order(created_at: :asc)
  end

  def set_live_record
    @live_record = current_user.live_records.find(params[:id])
  end

  def live_record_params
    params.require(:live_record).permit(:event_date, :title, :place, :memo, setlist_items_attributes: [ :id, :song_id, :_destroy ])
  end
end
