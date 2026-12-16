class LiveRecord < ApplicationRecord
  belongs_to :artist
  has_many :setlist_items, -> { order(:position) }, dependent: :destroy

  accepts_nested_attributes_for :setlist_items, reject_if: :all_blank, allow_destroy: true

  validates :event_date, presence: true
  validates :title, length: { maximum: 100 }
  validates :place, length: { maximum: 50 }
  validates :memo, length: { maximum: 1000 }
  validate :songs_must_belong_to_artist

  before_save :set_positions

  def self.search(keyword)
    keyword = "%#{keyword}%"
    left_joins(setlist_items: :song).where("artists.name ILIKE ? OR live_records.title ILIKE ? OR songs.title ILIKE ? OR live_records.place ILIKE ?", keyword, keyword, keyword, keyword).distinct
  end

  private

  def songs_must_belong_to_artist
    if setlist_items.any? { |setlist_item| setlist_item.song && setlist_item.song.artist_id != artist_id }
      errors.add(:base, "選んだアーティストの曲ではないものが含まれています")
    end
  end

  def set_positions
    setlist_items.reject(&:marked_for_destruction?).each.with_index(1) do |setlist_item, index|
      setlist_item.position = index
    end
  end
end
