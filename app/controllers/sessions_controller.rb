class SessionsController < ApplicationController
  def new
    redirect_to root_path if logged_in?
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
      reset_session
      session[:user_id] = user.id
      flash[:notice] = "Signed in as #{user.first_name} #{user.last_name} (#{user.role})."
      redirect_to root_path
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
end
