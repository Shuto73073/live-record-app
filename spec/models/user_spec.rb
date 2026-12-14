require "rails_helper"

RSpec.describe User, type: :model do
  it "名前・メールアドレス・パスワードがあれば有効であること" do
    user = build(:user)
    expect(user).to be_valid
  end

  describe "名前" do
    it "空だと無効であること" do
      user = build(:user, name: "")
      expect(user).to be_invalid
      expect(user.errors[:name]).to include("を入力してください")
    end

    it "51文字以上だと無効であること" do
      user = build(:user, name: "あ" * 51)
      expect(user).to be_invalid
      expect(user.errors[:name]).to include("は50文字以内で入力してください")
    end
  end

  describe "メールアドレス" do
    it "空だと無効であること" do
      user = build(:user, email: "")
      expect(user).to be_invalid
      expect(user.errors[:email]).to include("を入力してください")
    end

    it "すでに登録されているメールアドレスだと無効であること" do
      create(:user, email: "test@example.com")
      user = build(:user, email: "test@example.com")
      expect(user).to be_invalid
      expect(user.errors[:email]).to include("はすでに存在します")
    end

    it "メールアドレスの形式でないと無効であること" do
      user = build(:user, email: "test.example.com")
      expect(user).to be_invalid
      expect(user.errors[:email]).to include("は不正な値です")
    end

    it "大文字は小文字に、前後の空白は取り除いて保存されること" do
      user = create(:user, email: "  TEST@Example.com  ")
      expect(user.email).to eq("test@example.com")
    end
  end

  describe "パスワード" do
    it "空だと無効であること" do
      user = build(:user, password: "")
      expect(user).to be_invalid
      expect(user.errors[:password]).to include("を入力してください")
    end

    it "7文字以下だと無効であること" do
      user = build(:user, password: "a" * 7)
      expect(user).to be_invalid
      expect(user.errors[:password]).to include("は8文字以上で入力してください")
    end

    it "パスワードはそのままではなく、暗号化して保存されること" do
      user = create(:user, password: "password")
      expect(user.password_digest).to be_present
      expect(user.password_digest).not_to eq("password")
    end
  end

  describe "アーティストランキング" do
    it "ライブの回数が多い順に並び、回数が同じなら同じ順位になること" do
      user = create(:user)
      artist_a = create(:artist, user: user, name: "A")
      artist_b = create(:artist, user: user, name: "B")
      artist_c = create(:artist, user: user, name: "C")
      create(:live_record, artist: artist_a)
      create(:live_record, artist: artist_a)
      create(:live_record, artist: artist_b)
      create(:live_record, artist: artist_c)

      ranking = user.artist_ranking
      expect(ranking.map { |item| item[:artist] }).to eq([ artist_a, artist_b, artist_c ])
      expect(ranking.map { |item| item[:rank] }).to eq([ 1, 2, 2 ])
    end

    it "ライブ記録が0件のアーティストは表示されないこと" do
      user = create(:user)
      create(:artist, user: user)
      expect(user.artist_ranking).to be_empty
    end
  end

  describe "楽曲ランキング" do
    it "聴いた回数が多い順に並び、回数が同じなら同じ順位になること" do
      user = create(:user)
      artist = create(:artist, user: user)
      song_a = create(:song, artist: artist, title: "曲A")
      song_b = create(:song, artist: artist, title: "曲B")
      song_c = create(:song, artist: artist, title: "曲C")
      live_record1 = create(:live_record, artist: artist)
      live_record2 = create(:live_record, artist: artist)
      create(:setlist_item, live_record: live_record1, song: song_a)
      create(:setlist_item, live_record: live_record2, song: song_a)
      create(:setlist_item, live_record: live_record1, song: song_b)
      create(:setlist_item, live_record: live_record2, song: song_c)

      ranking = user.song_ranking
      expect(ranking.map { |item| item[:song] }).to eq([ song_a, song_b, song_c ])
      expect(ranking.map { |item| item[:rank] }).to eq([ 1, 2, 2 ])
    end

    it "セットリストに入っていない曲は表示されないこと" do
      user = create(:user)
      create(:song, artist: create(:artist, user: user))
      expect(user.song_ranking).to be_empty
    end

    it "アーティストを指定すると、そのアーティストの曲だけになること" do
      user = create(:user)
      artist = create(:artist, user: user)
      other_artist = create(:artist, user: user)
      song = create(:song, artist: artist)
      other_song = create(:song, artist: other_artist)
      create(:setlist_item, live_record: create(:live_record, artist: artist), song: song)
      create(:setlist_item, live_record: create(:live_record, artist: other_artist), song: other_song)

      ranking = user.song_ranking(artist)
      expect(ranking.map { |item| item[:song] }).to eq([ song ])
    end
  end
end
