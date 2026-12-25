Rails.application.routes.draw do
  root 'home#index'
  get 'home/demo', to: 'home#demo'

  resources :ads
  get 'ad-complete',to: 'ads#complete', as: 'ad_complete'

  resources :addresses
  resources :answers
  resources :blogs
  resources :biddings
  resources :companies
  resources :contacts
  resources :communities
  resources :orders
  resources :products
  resources :shoppings
  resources :notices
  resources :faqs
  resources :simulations
  resources :simulation_materials
  resources :portfolios
  resources :reservations
  resources :user_simulation_materials
  resources :user_point_logs
  resources :questions
  resources :reviews
  resources :requests
  resources :deletion_requests
  resources :shopping_carts
  resources :accepted_biddings
  resources :user_addresses
  resources :specialities

  #intro
  get 'intro', to: 'intro#index', as: 'intro'
  get 'privacy', to: 'intro#privacy', as: 'privacy'
  get 'agreement', to: 'intro#agreement', as: 'agreement'
  get 'point-charge', to: 'user_point_logs#new', as: 'point_charge'
  get 'point-charge/complete', to: 'user_point_logs#complete', as: 'point_charge_complete'
  get 'mypage',to: 'users#index', as: 'mypage'
  get 'contact-complete',to: 'contacts#complete', as: 'contact_complete'

  get 'my-ads', to: 'ads#my', as: 'my_ads'
  get 'my-accepted-biddings',to: 'accepted_biddings#my', as: 'my_accepted_biddings'
  get 'my',to: 'users#my', as: 'my'
  get 'my-biddings',to: 'biddings#my', as: 'my_biddings'
  get 'my-companies',to: 'companies#my', as: 'my_companies'
  get 'user-info/:id', to: 'users#show', as: 'user_info'
  get 'users/delete_confirm', to: 'users#delete_confirm', as: 'user_delete_confirm'
  get 'orders/complete', to: 'orders#complete', as: 'order_complete'
  get 'payments/new', to: 'payments#new', as: 'new_payment'
  post 'payments/callback', to: 'payments#callback', as: 'payment_callback'
  get 'payments/complete', to: 'payments#complete', as: 'payment_complete'
  get 'shares', :to=>'shares#index', as: 'shares'
  post 'biddings/accept/:id', to: 'biddings#accept', as: 'bidding_accept'

  # 사용자 인증
  scope 'users', module: 'users' do
    get 'login', to: 'sessions#new', as: 'new_user_session'
    post 'login', to: 'sessions#create', as: 'user_session'
    get 'logout', to: 'sessions#destroy', as: 'destroy_user_session'

    resource :password, only: [:new, :create, :edit, :update], as: 'user_password'
    resource :confirmation, only: [:new, :create, :show], as: 'user_confirmation'
    resource :registration, only: [:new, :create, :edit, :update, :destroy], path: '', as: 'user_registration'

    [:naver, :facebook, :twitter, :apple, :google_oauth2].each do |provider|
      post "auth/#{provider}", to: 'omniauth_callbacks#passthru', as: "user_#{provider}_omniauth_authorize"
      match "auth/#{provider}/callback", to: "omniauth_callbacks##{provider}", via: [:get, :post], as: "user_#{provider}_omniauth_callback"
    end
  end

  # 관리자 인증
  scope 'admins', module: 'admins' do
    get 'login', to: 'sessions#new', as: 'new_admin_session'
    post 'login', to: 'sessions#create', as: 'admin_session'
    get 'logout', to: 'sessions#destroy', as: 'destroy_admin_session'

    resource :registration, only: [:edit, :update], path: '', as: 'admin_registration'
  end

  # 관리자
  scope 'admin', module: 'admin', as: 'admin' do
    get '/' => 'home#index'

    resources :admins
    resources :admin_pictures
    resources :address_levels
    resources :addresses
    resources :ads
    resources :answers
    resources :blog_categories
    resources :blogs
    resources :biddings
    resources :accepted_biddings
    resources :contact_categories
    resources :contacts
    resources :charge_points
    resources :users
    resources :user_point_logs
    resources :product_categories
    resources :products
    resources :speciality_categories
    resources :specialities
    resources :speciality_men
    resources :orders
    resources :notices
    resources :faq_categories
    resources :faqs
    resources :companies
    resources :materials
    resources :reservations
    resources :simulation_categories
    resources :simulations
    resources :simulation_materials
    resources :user_simulation_materials
    resources :sizes
    resources :slides
    resources :settings
    resources :payments
    resources :questions
    resources :reviews
    resources :portfolios
  end
end
