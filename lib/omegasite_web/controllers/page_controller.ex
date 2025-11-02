defmodule OmegasiteWeb.PageController do
  use OmegasiteWeb, :controller

  def index(conn, _params) do
    render(conn, "index.html")
  end
end
