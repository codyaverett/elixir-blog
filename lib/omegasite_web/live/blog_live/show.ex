defmodule OmegasiteWeb.BlogLive.Show do
  use OmegasiteWeb, :live_view

  alias Omegasite.Blog

  @impl true
  def mount(_params, _session, socket) do
    {:ok, socket}
  end

  @impl true
  def handle_params(%{"id" => id}, _, socket) do
    post = Blog.get_post!(id)
    comments = Blog.list_comments(id)

    {:noreply,
     socket
     |> assign(:page_title, post.title)
     |> assign(:post, post)
     |> assign(:comments, comments)}
  end

  @impl true
  def handle_info({OmegasiteWeb.BlogLive.CommentComponent, {:saved, comment}}, socket) do
    comments = [comment | socket.assigns.comments]
    {:noreply, assign(socket, :comments, comments)}
  end

  @impl true
  def handle_event("delete_comment", %{"id" => id}, socket) do
    comment = Blog.get_comment!(id)
    {:ok, _} = Blog.delete_comment(comment)

    comments = Enum.reject(socket.assigns.comments, &(&1.id == id))
    {:noreply, assign(socket, :comments, comments)}
  end
end
