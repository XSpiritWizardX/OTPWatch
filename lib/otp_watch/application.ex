defmodule OTPWatch.Application do
  @moduledoc false
  use Application

  @impl true
  def start(_type, _args) do
    children = [
      OTPWatchWeb.Telemetry,
      {Phoenix.PubSub, name: OTPWatch.PubSub},
      OTPWatch.SessionTracker,
      OTPWatch.MetricsCollector,
      OTPWatchWeb.Endpoint
    ]

    opts = [strategy: :one_for_one, name: OTPWatch.Supervisor]
    Supervisor.start_link(children, opts)
  end

  @impl true
  def config_change(changed, _new, removed) do
    OTPWatchWeb.Endpoint.config_change(changed, removed)
    :ok
  end
end
