Rails.application.config.middleware.insert_before 0, Rack::Cors do
  allow do
    origins "http://localhost:8080",
            "http://127.0.0.1:8080",
            "http://10.255.255.254:8080",
            "http://172.18.30.49:8080"

    resource "*",
             headers: :any,
             methods: %i[get post put patch delete options head],
             expose: %w[Authorization],
             private_network: true
  end
end