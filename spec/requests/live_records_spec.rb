require "rails_helper"

RSpec.describe "LiveRecords", type: :request do
  let(:user) { create(:user) }
  let(:artist) { create(:artist, user: user) }

  before do
    post login_path, params: { email: user.email, password: "password" }
  end

  it "一覧ページに、登録したライブ記録が表示されること" do
    live_record = create(:live_record, artist: artist)
    get live_records_path
    expect(response).to have_http_status(:ok)
    expect(response.body).to include(live_record.title)
  end

  it "詳細ページに、セットリストの曲が表示されること" do
    live_record = create(:live_record, artist: artist)
    song = create(:song, artist: artist)
    create(:setlist_item, live_record: live_record, song: song)
    get live_record_path(live_record)
    expect(response).to have_http_status(:ok)
    expect(response.body).to include(song.title)
  end

  it "ライブ記録を登録できること" do
    expect {
      post live_records_path, params: { live_record: { artist_id: artist.id, event_date: "2026-05-01", title: "新しいライブ" } }
    }.to change(LiveRecord, :count).by(1)
    expect(response).to redirect_to(live_records_path)
  end

  it "ライブ記録を編集できること" do
    live_record = create(:live_record, artist: artist)
    patch live_record_path(live_record), params: { live_record: { artist_id: artist.id, title: "変更後のライブ名" } }
    expect(live_record.reload.title).to eq("変更後のライブ名")
    expect(response).to redirect_to(live_record_path(live_record))
  end

  it "ライブ記録を削除できること" do
    live_record = create(:live_record, artist: artist)
    expect {
      delete live_record_path(live_record)
    }.to change(LiveRecord, :count).by(-1)
    expect(response).to redirect_to(live_records_path)
  end
end
