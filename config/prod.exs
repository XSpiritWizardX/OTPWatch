import Config

config :otp_watch, OTPWatchWeb.Endpoint,
  url: [host: System.get_env("PHX_HOST") || "example.com", port: 443],
  http: [
    ip: {0, 0, 0, 0, 0, 0, 0, 0},
    port: String.to_integer(System.get_env("PORT") || "4000")
  ],
  secret_key_base: System.get_env("SECRET_KEY_BASE"),
  server: true,
  check_origin: false

config :logger, level: :info
