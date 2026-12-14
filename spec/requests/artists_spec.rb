require "rails_helper"

RSpec.describe "Artists", type: :request do
  let(:user) { create(:user) }

  before do
    post login_path, params: { email: user.email, password: "password" }
  end

  it "一覧ページに、登録したアーティストが表示されること" do
    artist = create(:artist, user: user)
    get artists_path
    expect(response).to have_http_status(:ok)
    expect(response.body).to include(artist.name)
  end

  it "詳細ページに、アーティストの曲が表示されること" do
    artist = create(:artist, user: user)
    song = create(:song, artist: artist)
    get artist_path(artist)
    expect(response).to have_http_status(:ok)
    expect(response.body).to include(song.title)
  end

  it "アーティストを登録できること" do
    expect {
      post artists_path, params: { artist: { name: "新しいアーティスト" } }
    }.to change(Artist, :count).by(1)
    expect(response).to redirect_to(artists_path)
  end

  it "アーティスト名を編集できること" do
    artist = create(:artist, user: user)
    patch artist_path(artist), params: { artist: { name: "変更後の名前" } }
    expect(artist.reload.name).to eq("変更後の名前")
    expect(response).to redirect_to(artist_path(artist))
  end

  it "アーティストを削除できること" do
    artist = create(:artist, user: user)
    expect {
      delete artist_path(artist)
    }.to change(Artist, :count).by(-1)
    expect(response).to redirect_to(artists_path)
  end

  it "ライブ記録があるアーティストは削除できないこと" do
    artist = create(:artist, user: user)
    create(:live_record, artist: artist)
    expect {
      delete artist_path(artist)
    }.not_to change(Artist, :count)
    expect(response).to redirect_to(artist_path(artist))
  end

  it "セットリストに登録されている曲は削除できないこと" do
    artist = create(:artist, user: user)
    live_record = create(:live_record, artist: artist)
    song = create(:song, artist: artist)
    create(:setlist_item, live_record: live_record, song: song)
    expect {
      patch artist_path(artist), params: { artist: { name: artist.name, songs_attributes: { "0" => { id: song.id, _destroy: "1" } } } }
    }.not_to change(Song, :count)
    expect(response).to redirect_to(edit_artist_path(artist))
  end
end
