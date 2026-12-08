class Request < ApplicationRecord
  has_one_attached :evidence

  belongs_to :user
  belongs_to :item, class_name: "LostItem", foreign_key: :lost_item_id

  enum :status, { pending: 0, accepted: 1, declined: 2 }, default: :pending, validate: true

  validates :message, :date, presence: true
  validate :user_must_be_student, on: :create
  validate :no_active_duplicate_request, on: :create
  validate :evidence_must_be_an_image

  private

  def evidence_must_be_an_image
    return unless evidence.attached?

    unless evidence.content_type.to_s.start_with?("image/")
      errors.add(:evidence, "must be a valid image file (e.g. PNG, JPG, GIF, WebP)")
    end
  end

  def user_must_be_student
    return if user.blank?
    unless user.student?
      errors.add(:user, "must be a student to submit a request")
    end
  end

  def no_active_duplicate_request
    return if user_id.blank? || lost_item_id.blank?

    if Request.where(user_id: user_id, lost_item_id: lost_item_id, status: %i[pending accepted]).exists?
      errors.add(:base, "You already have a pending or accepted request for this item.")
    end
  end
end
