class SessionsController < ApplicationController
  skip_before_action :require_login, only: %i[new create]

  def new
    redirect_to home_path if logged_in?
  end

  def create
    login_type = params[:login_type].to_s
    identifier = params[:identifier].to_s.strip

    user =
      case login_type
      when "student"
        User.student.find_by(student_id: identifier)
      when "staff"
        User.where(role: %i[staff admin]).find_by(staff_id: identifier)
      end

    if user&.authenticate(params[:password])
      return_to = session.delete(:return_to)
      reset_session
      session[:user_id] = user.id
      flash[:notice] = "Signed in as #{user.last_name}, #{user.first_name} (#{user.role})."
      redirect_to safe_redirect_path(return_to) || home_path
    else
      flash.now[:alert] = "Invalid role, ID, or password."
      render :new, status: :unprocessable_entity
    end
  end

  def destroy
    reset_session
    flash[:notice] = "You have been logged out."
    redirect_to login_path, status: :see_other
  end

  private

  def safe_redirect_path(path)
    return nil if path.blank?
    return nil unless path.start_with?("/") && !path.start_with?("//")
    return nil if path == login_path

    path
  end
end
