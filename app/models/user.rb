class User < ApplicationRecord
  has_secure_password

  has_many :artists, dependent: :destroy
  has_many :live_records, through: :artists
  has_many :songs, through: :artists

  normalizes :email, with: ->(email) { email.strip.downcase }

  validates :name, presence: true, length: { maximum: 50 }
  validates :email, presence: true, uniqueness: true, format: { with: URI::MailTo::EMAIL_REGEXP }
  validates :password, length: { minimum: 8 }, allow_nil: true

  def artist_ranking
    ranking = []

    artists.includes(:live_records).each do |artist|
      count = artist.live_records.length
      if count > 0
        ranking << { artist: artist, count: count }
      end
    end

    ranking = ranking.sort_by { |item| [ -item[:count], item[:artist].name ] }

    add_ranks(ranking)
  end

  def song_ranking(artist = nil)
    ranking = []

    target_songs = songs
    if artist
      target_songs = target_songs.where(artist: artist)
    end

    target_songs.includes(:artist, :setlist_items).each do |song|
      count = song.setlist_items.size
      if count > 0
        ranking << { song: song, count: count }
      end
    end

    ranking = ranking.sort_by { |item| [ -item[:count], item[:song].artist.name, item[:song].title ] }

    add_ranks(ranking)
  end

  def artists_by_complete_rate
    artists.includes(songs: :setlist_items).sort_by { |artist| [ -artist.complete_rate, artist.name ] }
  end

  private

  def add_ranks(ranking)
    ranking.each_with_index do |item, index|
      if index > 0 && item[:count] == ranking[index - 1][:count]
        item[:rank] = ranking[index - 1][:rank]
      else
        item[:rank] = index + 1
      end
    end

    ranking
  end
end
