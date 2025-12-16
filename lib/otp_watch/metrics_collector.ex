defmodule OTPWatch.MetricsCollector do
  @moduledoc """
  Polls VM metrics on an interval and broadcasts them to LiveViews.
  """

  use GenServer

  @interval 1_000
  @topic "metrics"

  def start_link(_opts) do
    GenServer.start_link(__MODULE__, %{}, name: __MODULE__)
  end

  def subscribe do
    Phoenix.PubSub.subscribe(OTPWatch.PubSub, @topic)
  end

  def latest do
    GenServer.call(__MODULE__, :latest)
  end

  @impl true
  def init(_opts) do
    state = %{
      last_context_switches: total_context_switches(),
      last_wall_clock: wall_clock_ms(),
      last_metrics: initial_metrics()
    }

    schedule_tick()
    {:ok, state}
  end

  @impl true
  def handle_call(:latest, _from, state) do
    {:reply, state.last_metrics, state}
  end

  @impl true
  def handle_info(:collect, state) do
    {metrics, updated_state} = collect(state)
    Phoenix.PubSub.broadcast(OTPWatch.PubSub, @topic, {:metrics, metrics})
    schedule_tick()
    {:noreply, %{updated_state | last_metrics: metrics}}
  end

  defp collect(state) do
    wall_clock = wall_clock_ms()
    context_switches = total_context_switches()

    interval_ms = max(wall_clock - state.last_wall_clock, 1)
    context_delta = max(context_switches - state.last_context_switches, 0)
    messages_per_second = Float.round(context_delta * 1000 / interval_ms, 2)

    metrics = %{
      active_users: OTPWatch.SessionTracker.count(),
      connected_processes: :erlang.system_info(:process_count),
      memory_bytes: :erlang.memory(:total),
      messages_per_second: messages_per_second,
      uptime_ms: wall_clock,
      timestamp: System.system_time(:millisecond)
    }

    new_state = %{
      state
      | last_context_switches: context_switches,
        last_wall_clock: wall_clock
    }

    {metrics, new_state}
  end

  defp initial_metrics do
    %{
      active_users: 0,
      connected_processes: :erlang.system_info(:process_count),
      memory_bytes: :erlang.memory(:total),
      messages_per_second: 0.0,
      uptime_ms: wall_clock_ms(),
      timestamp: System.system_time(:millisecond)
    }
  end

  defp schedule_tick do
    Process.send_after(self(), :collect, @interval)
  end

  defp total_context_switches do
    {_since_last_call, total} = :erlang.statistics(:context_switches)
    total
  end

  defp wall_clock_ms do
    {_delta, total} = :erlang.statistics(:wall_clock)
    total
  end
end
