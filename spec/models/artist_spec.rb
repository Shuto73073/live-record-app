require "rails_helper"

RSpec.describe Artist, type: :model do
  describe "コンプリート率" do
    it "曲が0件なら0%になること" do
      artist = create(:artist)
      expect(artist.reload.complete_rate).to eq(0)
    end

    it "曲が存在する場合も、1曲も聴いていなければ0%になること" do
      artist = create(:artist)
      create(:song, artist: artist)
      expect(artist.reload.complete_rate).to eq(0)
    end

    it "2曲中1曲を聴いていれば50%になること" do
      artist = create(:artist)
      song = create(:song, artist: artist)
      create(:song, artist: artist)
      create(:setlist_item, live_record: create(:live_record, artist: artist), song: song)
      expect(artist.reload.complete_rate).to eq(50)
    end

    it "全曲を聴いていれば100%になること" do
      artist = create(:artist)
      song = create(:song, artist: artist)
      create(:setlist_item, live_record: create(:live_record, artist: artist), song: song)
      expect(artist.reload.complete_rate).to eq(100)
    end
  end
end
