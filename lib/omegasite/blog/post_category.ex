defmodule Omegasite.Blog.PostCategory do
  use Ecto.Schema
  import Ecto.Changeset

  schema "post_categories" do
    belongs_to :post, Omegasite.Blog.Post
    belongs_to :category, Omegasite.Blog.Category
  end

  @doc false
  def changeset(post_category, attrs) do
    post_category
    |> cast(attrs, [:post_id, :category_id])
    |> validate_required([:post_id, :category_id])
  end
end
