
Rails.application.routes.draw do

  # =====================================
  # ADMINISTRATOR ROUTES
  # =====================================

  namespace :admin do

    resources :task_earnings, only: [:index] do
      member do
        patch :mark_paid
        patch :approve_withdrawal
        patch :reject_withdrawal
      end
    end
    resources :withdrawal_requests, only: [:index] do
      member do
        patch :approve
        patch :reject
        patch :mark_paid
      end
    end
    resources :registration_verifications, only: [:index] do
      member do
        patch :verify
        patch :reject
      end
    end

  end


  # =====================================
  # REGISTRATION PAYMENT SUBMISSION
  # =====================================

  get "/registration-payment",
      to: "registration_payments#new",
      as: :new_registration_payment

  post "/registration-payment",
       to: "registration_payments#create",
       as: :registration_payment
       post "/registration-payment/prompt",
     to: "registration_payments#prompt",
     as: :registration_payment_prompt

     post "/payments/request-withdrawal",
     to: "payments#request_combined_withdrawal",
     as: :request_combined_withdrawal_payments
  # =====================================
  # HOME PAGE
  # =====================================

  root "home#index"


  # =====================================
  # WRITING TASKS AND SUBMISSIONS
  # =====================================

  resources :writing_tasks do

    resources :submissions, only: [:new, :create] do

      collection do
        post :start
      end

      member do
        patch :autosave
        patch :finalize
      end

    end

  end


  # =====================================
  # SUBMISSION MANAGEMENT
  # =====================================

  resources :submissions, only: [:index, :show] do

    member do
      patch :approve
      patch :reject
    end

  end


  # =====================================
  # USER REGISTRATION
  # =====================================

  resources :registrations,
            only: [:new, :create],
            path: "register"


  # =====================================
  # LOGIN AND LOGOUT
  # =====================================

  get "/login",
      to: "sessions#new",
      as: :login

  post "/login",
       to: "sessions#create"

  delete "/logout",
         to: "sessions#destroy",
         as: :logout

delete "/switch-account",
       to: "sessions#switch_account",
       as: :switch_account

  # =====================================
  # PASSWORD RESET
  # =====================================

  get "/forgot-password",
      to: "password_resets#new",
      as: :new_password_reset

  post "/forgot-password",
       to: "password_resets#create"

  get "/reset-password/:token",
      to: "password_resets#edit",
      as: :edit_password_reset

  patch "/reset-password/:token",
        to: "password_resets#update",
        as: :password_reset


  # =====================================
  # MEMBER DASHBOARD
  # =====================================

  get "/dashboard",
      to: "dashboard#index",
      as: :dashboard


  # =====================================
  # MEMBER PROFILE
  # =====================================

  get "/profile",
      to: "profiles#show",
      as: :profile

  get "/profile/edit",
      to: "profiles#edit",
      as: :edit_profile

  patch "/profile",
        to: "profiles#update"

        get "/settings",
    to: "profiles#settings",
    as: :settings


  # =====================================
  # MEMBER PAYMENTS AND WITHDRAWALS
  # =====================================

  get "/payments",
      to: "payments#index",
      as: :payments


  # =====================================
  # MEMBER PAYOUT DETAILS
  # =====================================

  resource :payout_profile,
           only: [:edit, :update],
           path: "payout-profile"

end
