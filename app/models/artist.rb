class Artist < ApplicationRecord
  belongs_to :user
  has_many :songs, dependent: :destroy

  accepts_nested_attributes_for :songs, reject_if: :all_blank

  validates :name, presence: true, length: { maximum: 50 }, uniqueness: { scope: :user_id }
  validate :song_titles_must_be_unique

  private

  def song_titles_must_be_unique
    titles = songs.map(&:title)
    if titles.size != titles.uniq.size
      errors.add(:base, "同じ曲名が重複しています")
    end
  end
end
