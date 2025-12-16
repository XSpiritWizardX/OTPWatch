defmodule OTPWatchWeb.FallbackStaticController do
  use OTPWatchWeb, :controller

  @doc """
  Responds to favicon requests without erroring when no icon is present.
  """
  def favicon(conn, _params) do
    conn
    |> put_resp_content_type("image/x-icon")
    |> send_resp(204, "")
  end

  @doc """
  Handles Chrome DevTools well-known probe with a graceful 404.
  """
  def chrome_devtools(conn, _params) do
    send_resp(conn, 404, ~s({"error":"not-available"}))
  end
end
