import Config

config :otp_watch, ecto_repos: []

config :otp_watch, OTPWatchWeb.Endpoint,
  url: [host: "localhost"],
  render_errors: [formats: [html: OTPWatchWeb.ErrorHTML, json: OTPWatchWeb.ErrorJSON], layout: false],
  pubsub_server: OTPWatch.PubSub,
  live_view: [signing_salt: "B2aW6vbM"]

config :phoenix, :json_library, Jason

config :otp_watch, :generators,
  context_app: false,
  binary_id: false

# Import environment specific config
import_config "#{config_env()}.exs"
