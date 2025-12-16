import Config

config :otp_watch, OTPWatchWeb.Endpoint,
  http: [ip: {127, 0, 0, 1}, port: 4000],
  check_origin: false,
  code_reloader: true,
  debug_errors: true,
  secret_key_base: "7e1e6f3a0c6b5d873f92b2c8e6d4791f7d048eec2b304953c1c364f0a9d2b712",
  watchers: []

config :otp_watch, OTPWatchWeb.Endpoint,
  live_reload: [
    patterns: [
      ~r"priv/static/.*(js|css|png|jpeg|jpg|gif|svg)$",
      ~r"lib/otp_watch_web/(controllers|live|components)/.*(ex|heex)$",
      ~r"lib/otp_watch/(.+)\\.ex$",
      ~r"priv/gettext/.*(po)$"
    ]
  ]

config :logger, :console,
  format: "$time $metadata[$level] $message\\n",
  metadata: [:request_id]

config :phoenix, :stacktrace_depth, 20
config :phoenix, :plug_init_mode, :runtime
