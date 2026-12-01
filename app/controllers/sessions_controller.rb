
class SessionsController < ApplicationController

  def new
  end

  def create
    user = User.find_by(email: params[:email]&.downcase&.strip)

    if user && user.authenticate(params[:password])
      reset_session
      session[:user_id] = user.id

      redirect_to dashboard_path,
                  notice: "Welcome back to ScribePass!"
    else
      flash.now[:alert] = "Invalid email or password."
      render :new, status: :unprocessable_content
    end
  end

  # NORMAL LOGOUT

  def destroy
    reset_session

    redirect_to root_path,
                notice: "You have logged out successfully."
  end

  # SWITCH TO ANOTHER ACCOUNT

  def switch_account
    reset_session

    redirect_to login_path,
                notice: "You have been signed out. Log in with another account."
  end

end
