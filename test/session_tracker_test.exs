defmodule OTPWatch.SessionTrackerTest do
  use ExUnit.Case, async: false

  alias OTPWatch.SessionTracker

  test "tracks and cleans up monitored pids" do
    base = SessionTracker.count()

    pid = spawn(fn -> Process.sleep(:infinity) end)
    SessionTracker.track(pid)

    assert_wait(fn -> SessionTracker.count() == base + 1 end)

    Process.exit(pid, :kill)
    assert_wait(fn -> SessionTracker.count() == base end)
  end

  defp assert_wait(fun, attempts \\ 20) do
    if fun.() do
      :ok
    else
      if attempts <= 0 do
        flunk("condition did not become true")
      else
        Process.sleep(50)
        assert_wait(fun, attempts - 1)
      end
    end
  end
end
