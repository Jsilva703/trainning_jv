Rails.application.routes.draw do
  namespace :api do
    namespace :v1 do
      get "health", to: "health#show"

      post "auth/register", to: "auth#register"
      post "auth/login", to: "auth#login"
      get "auth/me", to: "auth#me"

      resource :athlete_profile, only: %i[show update]

      resources :training_weeks, only: %i[index show create] do
        resources :planned_sessions, only: %i[create]
      end

      resources :planned_sessions, only: %i[update] do
        resources :session_logs, only: %i[create]
      end

      resources :daily_checkins, only: %i[create] do
        collection do
          get :today
        end
      end

      post "recommendations/today", to: "recommendations#today"
      get "recommendations/today", to: "recommendations#show_today"
      post "recommendations/:id/accept", to: "recommendations#accept"
      post "recommendations/:id/dismiss", to: "recommendations#dismiss"

      get "consistency_scores/current_week", to: "consistency_scores#current_week"
      get "daily_loop/today", to: "daily_loop#today"

      namespace :admin do
        get "dashboard", to: "dashboard#show"
        resources :athletes, only: %i[index show]
        resources :integrations, only: %i[index]
      end

      namespace :community do
        resources :groups, only: %i[index show create] do
          post :join
          resources :posts, only: %i[index create]
        end
      end
    end
  end
end
