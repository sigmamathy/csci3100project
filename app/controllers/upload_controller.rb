class UploadController < ApplicationController
  before_action :require_staff_or_admin

  FACILITIES = [
    "University Library",
    "Science Centre",
    "Sir Run Run Shaw Hall",
    "Lady Shaw Building",
    "Ho Sin-Hang Engg Building",
    "Lee Shau Kee Building"
  ].freeze

  ITEM_TYPES = [
    "Electronics",
    "Card / ID",
    "Wallet / Purse",
    "Bag / Backpack",
    "Bottle / Umbrella",
    "Clothing / Accessories",
    "Books / Stationery",
    "Other"
  ].freeze

  def new
    @lost_item = LostItem.new
    @lost_item.facility = current_user.facility if current_user.staff?
  end

  def create
    @lost_item = LostItem.new(lost_item_params)
    @lost_item.facility = current_user.facility if current_user.staff?
    @lost_item.date = Date.current
    @lost_item.status = :opened

    if @lost_item.save
      redirect_to home_path, notice: "Lost item uploaded successfully."
    else
      @lost_item.item_picture.detach if @lost_item.item_picture.attached? && !@lost_item.item_picture.content_type.to_s.start_with?("image/")
    render :new, status: :unprocessable_entity
    end
  end

  private

  def require_staff_or_admin
    unless current_user.staff? || current_user.admin?
      redirect_to home_path, alert: "You are not authorized to upload lost items.", status: :see_other
    end
  end

  def lost_item_params
    params.require(:lost_item).permit(:facility, :item_type, :item_name, :item_picture)
  end
end
