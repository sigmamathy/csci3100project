class RecordsController < ApplicationController
  SORT_OPTIONS = [
    ["Latest", "latest"],
    ["Oldest", "oldest"],
    ["Name (A-to-Z)", "name_asc"],
    ["Name (Z-to-A)", "name_desc"]
  ].freeze

  ALL_STATUSES = %w[accepted pending declined].freeze

  def index
    if current_user.student?
      @requests = current_user.requests
        .includes(:evidence_attachment, item: :item_picture_attachment)
        .order(date: :desc, created_at: :desc)
    elsif current_user.staff? || current_user.admin?
      @facilities = UploadController::FACILITIES
      @item_types = UploadController::ITEM_TYPES
      @facility_locked = current_user.staff?
      @selected_facility = @facility_locked ? current_user.facility : params[:facility].to_s.strip
      @selected_item_type = params[:item_type].to_s.strip
      @selected_sort = params[:sort].presence || "latest"

      @selected_statuses =
        if params[:filtered].present?
          Array(params[:statuses]) & ALL_STATUSES
        else
          ALL_STATUSES
        end

      records = Request.joins(:user, :item)
        .where(users: { role: User.roles[:student] })
        .includes(:user, :item)

      records = records.where(status: @selected_statuses)
      records = records.where(lost_items: { facility: @selected_facility }) if @selected_facility.present?
      records = records.where(lost_items: { item_type: @selected_item_type }) if @selected_item_type.present?

      @requests =
        case @selected_sort
        when "oldest"
          records.order("requests.date ASC, requests.created_at ASC")
        when "name_asc"
          records.order(Arel.sql("LOWER(lost_items.item_name) ASC"), "requests.date DESC")
        when "name_desc"
          records.order(Arel.sql("LOWER(lost_items.item_name) DESC"), "requests.date DESC")
        else
          records.order("requests.date DESC, requests.created_at DESC")
        end
    else
      @requests = Request.none
    end
  end

  def destroy
    request_record = current_user.requests.find(params[:id])

    unless request_record.pending?
      redirect_to records_path, alert: "Only pending requests can be cancelled.", status: :see_other
      return
    end

    request_record.destroy!
    redirect_to records_path, notice: "Request cancelled.", status: :see_other
  end
end
