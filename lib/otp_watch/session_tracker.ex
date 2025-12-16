defmodule OTPWatch.SessionTracker do
  @moduledoc """
  Tracks LiveView sessions to surface an active user count.
  """

  use GenServer

  def start_link(_opts) do
    GenServer.start_link(__MODULE__, %{sessions: %{}}, name: __MODULE__)
  end

  def track(pid) when is_pid(pid) do
    GenServer.cast(__MODULE__, {:track, pid})
  end

  def count do
    GenServer.call(__MODULE__, :count)
  end

  @impl true
  def init(state) do
    {:ok, state}
  end

  @impl true
  def handle_cast({:track, pid}, %{sessions: sessions} = state) do
    if Map.has_key?(sessions, pid) do
      {:noreply, state}
    else
      ref = Process.monitor(pid)
      {:noreply, %{state | sessions: Map.put(sessions, pid, ref)}}
    end
  end

  @impl true
  def handle_call(:count, _from, %{sessions: sessions} = state) do
    {:reply, map_size(sessions), state}
  end

  @impl true
  def handle_info({:DOWN, ref, :process, pid, _reason}, %{sessions: sessions} = state) do
    sessions =
      sessions
      |> Enum.reject(fn {tracked_pid, tracked_ref} -> tracked_pid == pid && tracked_ref == ref end)
      |> Map.new()

    {:noreply, %{state | sessions: sessions}}
  end
end
