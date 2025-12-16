import Config

config :otp_watch, OTPWatchWeb.Endpoint,
  http: [ip: {127, 0, 0, 1}, port: 4002],
  secret_key_base: "c02b08cb9ccbf4b2eb5f4e18c56938f580084f477f9479c5e478caa19f5a9d38",
  server: false

config :logger, level: :warning
config :phoenix, :plug_init_mode, :runtime
