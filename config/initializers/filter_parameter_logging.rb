Rails.application.config.filter_parameters += %i[
  password
  password_digest
  token
  access_token
  refresh_token
]
