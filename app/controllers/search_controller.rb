class SearchController < ApplicationController
  before_action :require_student, only: :create
  before_action :require_can_delete_item, only: :destroy

  SORT_OPTIONS = [
    ["Latest", "latest"],
    ["Oldest", "oldest"],
    ["Name (A-to-Z)", "name_asc"],
    ["Name (Z-to-A)", "name_desc"]
  ].freeze

  def index
    @facilities = UploadController::FACILITIES
    @item_types = UploadController::ITEM_TYPES
    @selected_facility = params[:facility].to_s.strip
    @selected_item_type = params[:item_type].to_s.strip
    @selected_sort = params[:sort].presence || "latest"

    items = LostItem.opened.with_attached_item_picture
    items = items.where(facility: @selected_facility) if @selected_facility.present?
    items = items.where(item_type: @selected_item_type) if @selected_item_type.present?

    @lost_items =
      case @selected_sort
      when "oldest"
        items.order(date: :asc, created_at: :asc)
      when "name_asc"
        items.order(Arel.sql("LOWER(item_name) ASC"), date: :desc)
      when "name_desc"
        items.order(Arel.sql("LOWER(item_name) DESC"), date: :desc)
      else
        items.order(date: :desc, created_at: :desc)
      end
  end

  def show
    @lost_item = LostItem.find(params[:id])
    @existing_request = current_user.requests.where(item: @lost_item, status: %i[pending accepted]).exists?
    @request = Request.new
    @can_delete_lost_item = can_delete_item?(current_user, @lost_item)
  end

  def create
    @lost_item = LostItem.find(params[:id])

    if current_user.requests.where(item: @lost_item, status: %i[pending accepted]).exists?
      @existing_request = true
      @request = current_user.requests.build(request_params.merge(item: @lost_item, date: Date.current))
      flash.now[:alert] = "You already have a pending or accepted request for this item."
      render "search/show", status: :unprocessable_entity
      return
    end

    @request = current_user.requests.build(request_params.merge(item: @lost_item, status: :pending, date: Date.current))

    if @request.save
      flash[:notice] = "Request is sent."
      redirect_to home_path
    else
      if @request.evidence.attached? && !@request.evidence.content_type.to_s.start_with?("image/")
        @request.evidence.detach
      end
      render "search/show", status: :unprocessable_entity
    end
  end

  def destroy
    @lost_item = LostItem.find(params[:id])
    @lost_item.destroy!
    redirect_to search_path, notice: "Lost item deleted.", status: :see_other
  end

  private

  def require_student
    unless current_user.student?
      redirect_to home_path, alert: "Only students can submit claim requests.", status: :see_other
    end
  end

  def request_params
    params.fetch(:request, {}).permit(:message, :evidence)
  end

  def require_can_delete_item
    @lost_item = LostItem.find(params[:id])

    unless can_delete_item?(current_user, @lost_item)
      redirect_to search_item_path(@lost_item), alert: "You are not permitted to delete this item.", status: :see_other
    end
  end

  def can_delete_item?(user, item)
    return true if user.admin?
    return false unless user.staff?

    user.facility.present? && user.facility == item.facility
  end
end
