defmodule OTPWatchWeb.Router do
  use OTPWatchWeb, :router

  pipeline :browser do
    plug :accepts, ["html"]
    plug :fetch_session
    plug :fetch_live_flash
    plug :put_root_layout, html: {OTPWatchWeb.Layouts, :root}
    plug :protect_from_forgery
    plug :put_secure_browser_headers
  end

  scope "/", OTPWatchWeb do
    pipe_through :browser

    get "/favicon.ico", FallbackStaticController, :favicon
    get "/.well-known/appspecific/com.chrome.devtools.json", FallbackStaticController, :chrome_devtools
    live "/", DashboardLive
  end
end
