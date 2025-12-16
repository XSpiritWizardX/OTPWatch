defmodule OTPWatch.MetricsCollectorTest do
  use ExUnit.Case, async: false

  alias OTPWatch.MetricsCollector

  test "exposes current metrics structure" do
    metrics = MetricsCollector.latest()

    assert is_map(metrics)
    assert Map.has_key?(metrics, :active_users)
    assert Map.has_key?(metrics, :connected_processes)
    assert Map.has_key?(metrics, :memory_bytes)
    assert Map.has_key?(metrics, :messages_per_second)
    assert Map.has_key?(metrics, :uptime_ms)
  end

  test "broadcasts metric updates" do
    MetricsCollector.subscribe()

    # wait for the next poll tick
    assert_receive {:metrics, metrics}, 1_500
    assert is_number(metrics.messages_per_second)
  end
end
