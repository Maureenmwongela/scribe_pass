
class RegistrationsController < ApplicationController

  def new
    @user = User.new
  end

  def create
    @user = User.new(user_params)

    if @user.save
      session[:user_id] = @user.id
    
      RegistrationMailer.welcome(@user).deliver_later
    
      redirect_to dashboard_path,
                  notice: "Welcome to ScribePass! Your account has been created. A welcome email has been sent to your inbox."
    else
      render :new, status: :unprocessable_entity
    end
  end

  private

  def user_params
    params.require(:user).permit(
      :full_name,
      :email,
      :password,
      :password_confirmation
    )
  end

end
