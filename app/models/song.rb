class Song < ApplicationRecord
  belongs_to :artist
  has_many :setlist_items, dependent: :restrict_with_error

  validates :title, presence: true, length: { maximum: 100 }

  def listened?
    setlist_items.any?
  end
end
