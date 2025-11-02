defmodule Omegasite.Application do
  # See https://hexdocs.pm/elixir/Application.html
  # for more information on OTP Applications
  @moduledoc false

  use Application

  @impl true
  def start(_type, _args) do
    children = [
      # Start the Ecto repository
      Omegasite.Repo,
      # Start the Telemetry supervisor
      OmegasiteWeb.Telemetry,
      # Start the PubSub system
      {Phoenix.PubSub, name: Omegasite.PubSub},
      # Start the Endpoint (http/https)
      OmegasiteWeb.Endpoint
      # Start a worker by calling: Omegasite.Worker.start_link(arg)
      # {Omegasite.Worker, arg}
    ]

    # See https://hexdocs.pm/elixir/Supervisor.html
    # for other strategies and supported options
    opts = [strategy: :one_for_one, name: Omegasite.Supervisor]
    Supervisor.start_link(children, opts)
  end

  # Tell Phoenix to update the endpoint configuration
  # whenever the application is updated.
  @impl true
  def config_change(changed, _new, removed) do
    OmegasiteWeb.Endpoint.config_change(changed, removed)
    :ok
  end
end
