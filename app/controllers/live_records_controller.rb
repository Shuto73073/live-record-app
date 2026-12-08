class LiveRecordsController < ApplicationController
  def index
    @live_records = current_user.live_records.includes(:artist).order(event_date: :desc)
  end
end
