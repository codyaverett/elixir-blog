defmodule OmegasiteWeb.BlogLive.FormComponent do
  use OmegasiteWeb, :live_component

  alias Omegasite.Blog

  @impl true
  def render(assigns) do
    ~H"""
    <div class="max-w-2xl mx-auto p-4">
      <h1 class="text-2xl font-bold mb-4"><%= @title %></h1>
      <p class="text-gray-600 mb-6">Use this form to manage blog posts</p>

      <form phx-submit="save" phx-change="validate" phx-target={@myself} id="post-form" class="space-y-4">
        <div>
          <label class="block text-sm font-medium text-gray-700">Title</label>
          <input type="text" name="post[title]" value={@form.data.title} class="mt-1 block w-full rounded-md border-gray-300 shadow-sm" />
        </div>

        <div>
          <label class="block text-sm font-medium text-gray-700">Slug</label>
          <input type="text" name="post[slug]" value={@form.data.slug} class="mt-1 block w-full rounded-md border-gray-300 shadow-sm" />
        </div>

        <div>
          <label class="block text-sm font-medium text-gray-700">Excerpt</label>
          <textarea name="post[excerpt]" rows="3" class="mt-1 block w-full rounded-md border-gray-300 shadow-sm"><%= @form.data.excerpt %></textarea>
        </div>

        <div>
          <label class="block text-sm font-medium text-gray-700">Body</label>
          <textarea name="post[body]" rows="10" class="mt-1 block w-full rounded-md border-gray-300 shadow-sm"><%= @form.data.body %></textarea>
        </div>

        <div>
          <label class="block text-sm font-medium text-gray-700">Featured Image URL</label>
          <input type="text" name="post[featured_image]" value={@form.data.featured_image} class="mt-1 block w-full rounded-md border-gray-300 shadow-sm" />
        </div>

        <div>
          <label class="block text-sm font-medium text-gray-700">Published At</label>
          <input type="datetime-local" name="post[published_at]" class="mt-1 block w-full rounded-md border-gray-300 shadow-sm" />
        </div>

        <input type="hidden" name="post[user_id]" value={@current_user.id} />

        <div class="flex justify-end gap-2 pt-4">
          <button type="submit" class="px-4 py-2 bg-blue-600 text-white rounded-md hover:bg-blue-700">
            Save Post
          </button>
        </div>
      </form>
    </div>
    """
  end

  @impl true
  def update(%{post: post} = assigns, socket) do
    {:ok,
     socket
     |> assign(assigns)}
  end

  @impl true
  def handle_event("validate", %{"post" => _post_params}, socket) do
    {:noreply, socket}
  end

  def handle_event("save", %{"post" => post_params}, socket) do
    save_post(socket, socket.assigns.action, post_params)
  end

  defp save_post(socket, :edit, post_params) do
    case Blog.update_post(socket.assigns.post, post_params) do
      {:ok, post} ->
        notify_parent({:saved, post})

        {:noreply,
         socket
         |> put_flash(:info, "Post updated successfully")}

      {:error, _changeset} ->
        {:noreply, put_flash(socket, :error, "Failed to update post")}
    end
  end

  defp save_post(socket, :new, post_params) do
    case Blog.create_post(post_params) do
      {:ok, post} ->
        notify_parent({:saved, post})

        {:noreply,
         socket
         |> put_flash(:info, "Post created successfully")}

      {:error, _changeset} ->
        {:noreply, put_flash(socket, :error, "Failed to create post")}
    end
  end

  defp notify_parent(msg), do: send(self(), {__MODULE__, msg})
end
