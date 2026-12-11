class Artist < ApplicationRecord
  belongs_to :user
  has_many :songs, dependent: :destroy
  has_many :live_records, dependent: :restrict_with_error

  accepts_nested_attributes_for :songs, reject_if: :all_blank, allow_destroy: true

  validates :name, presence: true, length: { maximum: 50 }, uniqueness: { scope: :user_id }
  validate :song_titles_must_be_unique

  def listened_songs_count
    songs.select { |song| song.listened? }.size
  end

  def complete_rate
    if songs.empty?
      0
    else
      listened_songs_count * 100 / songs.size
    end
  end

  private

  def song_titles_must_be_unique
    titles = songs.reject(&:marked_for_destruction?).map(&:title)
    if titles.size != titles.uniq.size
      errors.add(:base, "同じ曲名が重複しています")
    end
  end
end
