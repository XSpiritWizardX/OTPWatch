defmodule OTPWatchWeb.DashboardLive do
  use OTPWatchWeb, :live_view

  @history_points 24

  @impl true
  def mount(_params, _session, socket) do
    metrics = OTPWatch.MetricsCollector.latest()

    if connected?(socket) do
      OTPWatch.SessionTracker.track(self())
      OTPWatch.MetricsCollector.subscribe()
    end

    history =
      %{
        messages: [metrics.messages_per_second],
        memory: [bytes_to_mb(metrics.memory_bytes)],
        processes: [metrics.connected_processes]
      }
      |> cap_history()

    {:ok,
     socket
     |> assign(:metrics, metrics)
     |> assign(:history, history)}
  end

  @impl true
  def handle_info({:metrics, metrics}, socket) do
    history =
      socket.assigns.history
      |> push(:messages, metrics.messages_per_second)
      |> push(:memory, bytes_to_mb(metrics.memory_bytes))
      |> push(:processes, metrics.connected_processes)
      |> cap_history()

    {:noreply, assign(socket, metrics: metrics, history: history)}
  end

  @impl true
  def render(assigns) do
    ~H"""
    <div class="grid cols-2">
      <div>
        <h2 class="brand" style="margin: 0 0 6px;">Live system pulse</h2>
        <p class="tagline">Beam internals streaming every second via GenServers + LiveView.</p>
      </div>
      <div style="display: flex; justify-content: flex-end; align-items: center; gap: 10px; color: var(--muted);">
        <span>Last update</span>
        <strong><%= format_time(@metrics.timestamp) %></strong>
      </div>
    </div>

    <div class="grid cols-3" style="margin-top: 16px;">
      <div class="card">
        <h3>Active users</h3>
        <div class="metric">
          <%= @metrics.active_users %>
          <span class="unit">live sessions</span>
        </div>
        <div class="subtext">Tracked via monitored LiveView pids.</div>
      </div>

      <div class="card">
        <h3>Connected processes</h3>
        <div class="metric">
          <%= @metrics.connected_processes %>
          <span class="unit">BEAM</span>
        </div>
        <div class="subtext">Counts every process on the node.</div>
      </div>

      <div class="card">
        <h3>Memory usage</h3>
        <div class="metric">
          <%= format_bytes(@metrics.memory_bytes) %>
        </div>
        <div class="subtext">Total memory footprint for the VM.</div>
      </div>

      <div class="card">
        <h3>Messages / sec</h3>
        <div class="metric">
          <%= @metrics.messages_per_second %>
        </div>
        <div class="subtext">Derived from VM context switches.</div>
        <div class="chart">
          <%= for height <- scaled(@history.messages) do %>
            <div class="chart-bar" style={"height: #{height}%"}></div>
          <% end %>
        </div>
      </div>

      <div class="card">
        <h3>Process load</h3>
        <div class="metric">
          <%= List.last(@history.processes) || 0 %>
        </div>
        <div class="subtext">Rolling view of process volume.</div>
        <div class="chart">
          <%= for height <- scaled(@history.processes) do %>
            <div class="chart-bar alt" style={"height: #{height}%"}></div>
          <% end %>
        </div>
      </div>

      <div class="card">
        <h3>Uptime</h3>
        <div class="metric">
          <%= format_uptime(@metrics.uptime_ms) %>
        </div>
        <div class="subtext">Since BEAM boot.</div>
      </div>
    </div>
    """
  end

  defp push(history, key, value) do
    Map.update(history, key, [value], fn list -> list ++ [value] end)
  end

  defp cap_history(history) do
    Enum.into(history, %{}, fn {k, list} ->
      {k, Enum.take(list |> Enum.reverse(), @history_points) |> Enum.reverse()}
    end)
  end

  defp scaled([]), do: []

  defp scaled(values) do
    max_value = Enum.max(values ++ [1])

    Enum.map(values, fn value ->
      ratio = value / max_value
      Float.round(ratio * 100, 1)
    end)
  end

  defp bytes_to_mb(bytes) do
    Float.round(bytes / 1_048_576, 2)
  end

  defp format_bytes(bytes) do
    "#{bytes_to_mb(bytes)} MB"
  end

  defp format_uptime(ms) do
    seconds = div(ms, 1000)
    minutes = div(seconds, 60)
    hours = div(minutes, 60)
    days = div(hours, 24)

    cond do
      days > 0 -> "#{days}d #{rem(hours, 24)}h"
      hours > 0 -> "#{hours}h #{rem(minutes, 60)}m"
      minutes > 0 -> "#{minutes}m #{rem(seconds, 60)}s"
      true -> "#{seconds}s"
    end
  end

  defp format_time(nil), do: "--"
  defp format_time(timestamp_ms) do
    timestamp_ms
    |> DateTime.from_unix!(:millisecond)
    |> Calendar.strftime("%H:%M:%S")
  end
end
