class RequestsController < ApplicationController
  before_action :require_staff_or_admin, only: %i[show accept decline]
  before_action :require_admin, only: :destroy

  def show
    set_review_request
  end

  def accept
    set_review_request
    unless @request.pending?
      redirect_to review_request_path(@request), alert: "Only pending requests can be accepted.", status: :see_other
      return
    end

    Request.transaction do
      @request.update!(status: :accepted, decline_reason: nil)
      @request.item.update!(status: :closed)

    Request.where(lost_item_id: @request.lost_item_id)
        .where.not(id: @request.id)
        .update_all(
          status: Request.statuses[:declined],
          decline_reason: "Request declined. The lost item was claimed by another user.",
          updated_at: Time.current
        )
    end

    redirect_to records_path, notice: "Request ##{@request.id} has been accepted.", status: :see_other
  end

  def decline
    set_review_request
    unless @request.pending?
      redirect_to review_request_path(@request), alert: "Only pending requests can be declined.", status: :see_other
      return
    end

    reason = params.dig(:request, :decline_reason).to_s.strip
    if reason.blank?
      flash.now[:alert] = "Please enter a decline reason before declining."
      render :show, status: :unprocessable_entity
      return
    end

    @request.update!(status: :declined, decline_reason: reason)
    redirect_to records_path, notice: "Request ##{@request.id} has been declined.", status: :see_other
  end

  def destroy
    set_review_request
    @request.destroy!
    redirect_to records_path, notice: "Request ##{@request.id} has been deleted.", status: :see_other
  end

  private

  def require_staff_or_admin
    unless current_user.staff? || current_user.admin?
      redirect_to home_path, alert: "You are not authorized to view that page.", status: :see_other
    end
  end

  def require_admin
    unless current_user.admin?
      redirect_to home_path, alert: "Only admins can delete records.", status: :see_other
    end
  end

  def set_review_request
    scope = Request.includes(:user, :evidence_attachment, item: :item_picture_attachment)
    if current_user.staff?
      scope = scope.joins(:item).where(lost_items: { facility: current_user.facility })
    end
    @request = scope.find(params[:id])
  end
end
