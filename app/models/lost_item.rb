class LostItem < ApplicationRecord
  has_many :requests, foreign_key: :lost_item_id, dependent: :destroy
  has_one_attached :item_picture

  enum :status, { opened: 0, closed: 1 }, default: :opened, validate: true

  validates :facility, :item_name, :item_type, :date, presence: true
  validate :item_picture_must_be_an_image

  private

  def item_picture_must_be_an_image
    return unless item_picture.attached?

    unless item_picture.content_type.to_s.start_with?("image/")
      errors.add(:item_picture, "must be a valid image file (e.g. PNG, JPG, GIF, WebP)")
    end
  end
end
