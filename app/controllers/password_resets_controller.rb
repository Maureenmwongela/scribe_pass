
class PasswordResetsController < ApplicationController

    def new
    end
  
    def create
      user = User.find_by(email: params[:email]&.downcase&.strip)
  
      PasswordResetMailer.reset_email(user).deliver_now if user
  
      redirect_to login_path,
        notice: "If an account exists with that email, password reset instructions have been sent."
    end
  
    def edit
      @user = User.find_by_token_for(:password_reset, params[:token])
  
      unless @user
        redirect_to new_password_reset_path,
          alert: "This password reset link is invalid or has expired."
      end
    end
  
    def update
      @user = User.find_by_token_for(:password_reset, params[:token])
  
      unless @user
        redirect_to new_password_reset_path,
          alert: "This password reset link is invalid or has expired."
        return
      end
  
      if params[:password].blank? || params[:password_confirmation].blank?
        flash.now[:alert] = "Please enter and confirm your new password."
        render :edit, status: :unprocessable_entity
  
      elsif @user.update(
        password: params[:password],
        password_confirmation: params[:password_confirmation]
      )
        session.delete(:user_id)
  
        redirect_to login_path,
          notice: "Your password has been changed successfully. Please log in."
  
      else
        flash.now[:alert] = @user.errors.full_messages.to_sentence
        render :edit, status: :unprocessable_entity
      end
    end
  
  end
  