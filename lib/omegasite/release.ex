defmodule Omegasite.Release do
  @moduledoc """
  Used for performing database migration and health checks in production mode.
  """

  @app :omegasite

  def migrate do
    load_app()

    for repo <- repos() do
      {:ok, _, _} = Ecto.Migrator.with_repo(repo, &Ecto.Migrator.run(&1, :up, all: true))
    end
  end

  def rollback(repo, version) do
    load_app()
    {:ok, _, _} = Ecto.Migrator.with_repo(repo, &Ecto.Migrator.run(&1, :down, to: version))
  end

  def healthcheck do
    load_app()

    case Ecto.Migrator.with_repo(Omegasite.Repo, fn repo ->
           Ecto.Adapters.SQL.query!(repo, "SELECT 1")
         end) do
      {:ok, _} -> :ok
      {:error, _} -> :error
    end
  end

  defp repos do
    Application.fetch_env!(@app, :ecto_repos)
  end

  defp load_app do
    Application.load(@app)
  end
end
