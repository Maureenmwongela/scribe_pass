
class ProfilesController < ApplicationController

  before_action :require_login

  def show
    @user = current_user
  end

  def settings
    @user = current_user
  end

  def edit
    @user = current_user
  end

  def update
    @user = current_user

    if @user.update(profile_params)
      redirect_to settings_path,
                  notice: "Your profile has been updated successfully."
    else
      render :edit, status: :unprocessable_entity
    end
  end

  private

  def require_login
    unless current_user
      redirect_to login_path,
                  alert: "Please log in to access your profile."
    end
  end

  def profile_params
    params.require(:user).permit(:full_name, :email)
  end

end
