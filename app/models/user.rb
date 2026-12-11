class User < ApplicationRecord
  has_secure_password

  has_many :artists, dependent: :destroy
  has_many :live_records, through: :artists

  normalizes :email, with: ->(email) { email.strip.downcase }

  validates :name, presence: true, length: { maximum: 50 }
  validates :email, presence: true, uniqueness: true, format: { with: URI::MailTo::EMAIL_REGEXP }
  validates :password, length: { minimum: 8 }, allow_nil: true

  def artist_ranking
    ranking = []

    artists.includes(:live_records).each do |artist|
      count = artist.live_records.size
      if count > 0
        ranking << { artist: artist, count: count }
      end
    end

    ranking = ranking.sort_by { |item| [ -item[:count], item[:artist].name ] }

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
