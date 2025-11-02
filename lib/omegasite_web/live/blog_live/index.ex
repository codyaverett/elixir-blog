defmodule OmegasiteWeb.BlogLive.Index do
  use OmegasiteWeb, :live_view

  alias Omegasite.Blog
  alias Omegasite.Blog.Post

  @impl true
  def mount(_params, _session, socket) do
    {:ok, assign(socket, :posts, Blog.list_posts())}
  end

  @impl true
  def handle_params(params, _url, socket) do
    {:noreply, apply_action(socket, socket.assigns.live_action, params)}
  end

  defp apply_action(socket, :edit, %{"id" => id}) do
    socket
    |> assign(:page_title, "Edit Post")
    |> assign(:post, Blog.get_post!(id))
  end

  defp apply_action(socket, :new, _params) do
    socket
    |> assign(:page_title, "New Post")
    |> assign(:post, %Post{})
  end

  defp apply_action(socket, :index, _params) do
    socket
    |> assign(:page_title, "Posts")
    |> assign(:post, nil)
  end

  @impl true
  def handle_info({OmegasiteWeb.BlogLive.FormComponent, {:saved, post}}, socket) do
    posts = [post | Enum.reject(socket.assigns.posts, &(&1.id == post.id))]
    {:noreply, assign(socket, :posts, posts)}
  end

  @impl true
  def handle_event("delete", %{"id" => id}, socket) do
    post = Blog.get_post!(id)
    {:ok, _} = Blog.delete_post(post)

    posts = Enum.reject(socket.assigns.posts, &(&1.id == id))
    {:noreply, assign(socket, :posts, posts)}
  end
end
