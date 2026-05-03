Rails.application.routes.draw do
  get "up" => "rails/health#show", as: :rails_health_check

  # Temporary stub — replaced by dashboard in task 9.1
  root "dashboard#index"
end
