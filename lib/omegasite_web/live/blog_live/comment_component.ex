defmodule OmegasiteWeb.BlogLive.CommentComponent do
  use OmegasiteWeb, :live_component

  alias Omegasite.Blog

  @impl true
  def render(assigns) do
    ~H"""
    <div class="mb-6 p-4 bg-gray-50 rounded-lg">
      <h3 class="text-lg font-semibold mb-4">Add a comment</h3>
      <form phx-submit="save" phx-target={@myself} id="comment-form-#{@post_id}" class="space-y-4">
        <div>
          <label class="block text-sm font-medium text-gray-700">Your comment</label>
          <textarea name="comment[body]" rows="4" class="mt-1 block w-full rounded-md border-gray-300 shadow-sm"></textarea>
        </div>

        <input type="hidden" name="comment[user_id]" value={@current_user.id} />
        <input type="hidden" name="comment[post_id]" value={@post_id} />

        <button type="submit" class="px-4 py-2 bg-blue-600 text-white rounded-md hover:bg-blue-700">
          Post Comment
        </button>
      </form>
    </div>
    """
  end

  @impl true
  def update(%{post_id: post_id, current_user: current_user} = assigns, socket) do
    {:ok,
     socket
     |> assign(assigns)
     |> assign(:post_id, post_id)
     |> assign(:current_user, current_user)}
  end

  @impl true
  def handle_event("save", %{"comment" => comment_params}, socket) do
    case Blog.create_comment(comment_params) do
      {:ok, comment} ->
        notify_parent({:saved, comment})

        {:noreply,
         socket
         |> put_flash(:info, "Comment posted successfully")}

      {:error, _changeset} ->
        {:noreply, put_flash(socket, :error, "Failed to post comment")}
    end
  end

  defp notify_parent(msg), do: send(self(), {__MODULE__, msg})
end
