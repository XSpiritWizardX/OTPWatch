## OTPWatch

Phoenix LiveView dashboard that visualizes BEAM health in real time.

### What it shows
- **Active users** — LiveView sessions tracked via a monitored GenServer.
- **Connected processes** — VM process count.
- **Memory usage** — Total BEAM memory footprint.
- **Messages/sec** — Approx from VM context switches every second.
- **Uptime** — BEAM uptime formatted for humans.

### How it works
- `OTPWatch.SessionTracker` monitors LiveView PIDs and broadcasts the active count.
- `OTPWatch.MetricsCollector` polls VM stats every second and broadcasts over `Phoenix.PubSub`.
- `DashboardLive` renders the metrics stream with lightweight charts (JS pulled from CDN).

### Run it
```bash
. ~/.asdf/asdf.sh        # ensure Elixir 1.15/OTP 26 in your shell
cd ~/OTPWatch
mix deps.get
mix phx.server
```
Open http://localhost:4000. Live reload is optional; install `inotify-tools` if you want it on Linux.

### Tests
Run `mix test` to exercise the trackers/metrics pipeline.
