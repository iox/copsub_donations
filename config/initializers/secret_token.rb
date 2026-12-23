# Be sure to restart your server when you modify this file.

# The secret is never committed, because this repository is public. In production,
# set SECRET_KEY_BASE in .env.production (use `rake secret` to generate a value).
# The app refuses to start without it.
secret_key_base =
  if Rails.env.production?
    ENV['SECRET_KEY_BASE'].to_s
  else
    ENV['SECRET_KEY_BASE'].presence || 'insecure secret, only for development and test ' * 2
  end

if secret_key_base.length < 64
  raise 'SECRET_KEY_BASE is missing or too short, set it in .env.production (use `rake secret`)'
end

CopsubDonations::Application.config.secret_key_base = secret_key_base

# Hobo signs the password reset and invitation links with secret_token, not with
# secret_key_base. When it is not set, anyone can calculate a valid link.
CopsubDonations::Application.config.secret_token =
  OpenSSL::HMAC.hexdigest('SHA256', secret_key_base, 'hobo lifecycle keys')
