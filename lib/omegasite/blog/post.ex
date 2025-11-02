defmodule Omegasite.Blog.Post do
  use Ecto.Schema
  import Ecto.Changeset

  schema "posts" do
    field :title, :string
    field :body, :string
    field :slug, :string
    field :excerpt, :string
    field :featured_image, :string
    field :published_at, :naive_datetime

    belongs_to :user, Omegasite.Accounts.User
    has_many :comments, Omegasite.Blog.Comment, on_delete: :delete_all
    many_to_many :categories, Omegasite.Blog.Category, join_through: Omegasite.Blog.PostCategory, on_delete: :delete_all

    timestamps()
  end

  @doc false
  def changeset(post, attrs) do
    post
    |> cast(attrs, [:title, :slug, :body, :excerpt, :featured_image, :published_at, :user_id])
    |> validate_required([:title, :slug, :body, :excerpt, :featured_image, :published_at, :user_id])
    |> unique_constraint(:slug)
  end
end
