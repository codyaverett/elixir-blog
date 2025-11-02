# LiveView Components Documentation

## Overview

Omegasite uses Phoenix LiveView for real-time, interactive user interfaces. This document covers the LiveView components, their structure, and how to extend them.

## Component Structure

### BlogLive.Index

**Location**: `lib/omegasite_web/live/blog_live/index.ex`

**Templates**: `lib/omegasite_web/live/blog_live/index.html.heex`

**Purpose**: Display, create, edit, and delete blog posts

**Routes**:
- `GET /blog/posts` - `:index` action
- `GET /blog/posts/new` - `:new` action
- `GET /blog/posts/:id/edit` - `:edit` action

#### Module Structure

```elixir
defmodule OmegasiteWeb.BlogLive.Index do
  use OmegasiteWeb, :live_view

  alias Omegasite.Blog
  alias Omegasite.Blog.Post

  # Mount: Initialize component state
  @impl true
  def mount(_params, _session, socket) do
    {:ok, assign(socket, :posts, Blog.list_posts())}
  end

  # Handle URL parameters
  @impl true
  def handle_params(params, _url, socket) do
    {:noreply, apply_action(socket, socket.assigns.live_action, params)}
  end

  # Handle actions (new, edit, index)
  defp apply_action(socket, :new, _params) do
    socket
    |> assign(:page_title, "New Post")
    |> assign(:post, %Post{})
  end

  # Handle events (delete)
  @impl true
  def handle_event("delete", %{"id" => id}, socket) do
    post = Blog.get_post!(id)
    {:ok, _} = Blog.delete_post(post)
    posts = Enum.reject(socket.assigns.posts, &(&1.id == id))
    {:noreply, assign(socket, :posts, posts)}
  end

  # Handle messages from child components
  @impl true
  def handle_info({OmegasiteWeb.BlogLive.FormComponent, {:saved, post}}, socket) do
    posts = [post | Enum.reject(socket.assigns.posts, &(&1.id == post.id))]
    {:noreply, assign(socket, :posts, posts)}
  end
end
```

#### Key Functions

| Function | Purpose |
|----------|---------|
| `mount/3` | Initialize component, load data |
| `handle_params/3` | Handle route changes |
| `handle_event/3` | Handle user events (click, submit, etc.) |
| `handle_info/2` | Handle messages from other processes |
| `apply_action/3` | Apply route-based actions |

### BlogLive.Show

**Location**: `lib/omegasite_web/live/blog_live/show.ex`

**Templates**: `lib/omegasite_web/live/blog_live/show.html.heex`

**Purpose**: Display single post with comments

**Routes**:
- `GET /blog/posts/:id` - `:show` action

#### Component Structure

```elixir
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
```

### FormComponent

**Location**: `lib/omegasite_web/live/blog_live/form_component.ex`

**Purpose**: Reusable form for creating/editing posts

**Used by**: `BlogLive.Index`

#### Component Structure

```elixir
defmodule OmegasiteWeb.BlogLive.FormComponent do
  use OmegasiteWeb, :live_component

  alias Omegasite.Blog

  # Update with initial data
  @impl true
  def update(%{post: post} = assigns, socket) do
    {:ok,
     socket
     |> assign(assigns)}
  end

  # Validate form input
  @impl true
  def handle_event("validate", %{"post" => post_params}, socket) do
    {:noreply, socket}
  end

  # Save post
  def handle_event("save", %{"post" => post_params}, socket) do
    save_post(socket, socket.assigns.action, post_params)
  end

  defp save_post(socket, :edit, post_params) do
    case Blog.update_post(socket.assigns.post, post_params) do
      {:ok, post} ->
        notify_parent({:saved, post})
        {:noreply, put_flash(socket, :info, "Post updated successfully")}
      {:error, _changeset} ->
        {:noreply, put_flash(socket, :error, "Failed to update post")}
    end
  end

  defp save_post(socket, :new, post_params) do
    case Blog.create_post(post_params) do
      {:ok, post} ->
        notify_parent({:saved, post})
        {:noreply, put_flash(socket, :info, "Post created successfully")}
      {:error, _changeset} ->
        {:noreply, put_flash(socket, :error, "Failed to create post")}
    end
  end

  defp notify_parent(msg), do: send(self(), {__MODULE__, msg})
end
```

### CommentComponent

**Location**: `lib/omegasite_web/live/blog_live/comment_component.ex`

**Purpose**: Handle comment form and submission

**Used by**: `BlogLive.Show`

#### Component Structure

```elixir
defmodule OmegasiteWeb.BlogLive.CommentComponent do
  use OmegasiteWeb, :live_component

  alias Omegasite.Blog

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
        {:noreply, put_flash(socket, :info, "Comment posted successfully")}
      {:error, _changeset} ->
        {:noreply, put_flash(socket, :error, "Failed to post comment")}
    end
  end

  defp notify_parent(msg), do: send(self(), {__MODULE__, msg})
end
```

## Template Syntax

### HEEx (HTML+EEx)

Omegasite uses HEEx (HTML+Elixir EEx) templates:

```heex
<!-- Variables -->
<h1><%= @post.title %></h1>

<!-- Conditionals -->
<%= if @current_user do %>
  <a href="/logout">Logout</a>
<% else %>
  <a href="/login">Login</a>
<% end %>

<!-- Loops -->
<table>
  <%= for post <- @posts do %>
    <tr>
      <td><%= post.title %></td>
      <td><%= post.slug %></td>
    </tr>
  <% end %>
</table>

<!-- Events -->
<button phx-click="delete" phx-value-id={post.id}>Delete</button>

<!-- Components -->
<.live_component
  module={OmegasiteWeb.BlogLive.FormComponent}
  id={@post.id || :new}
  post={@post}
  action={@live_action}
/>
```

### Event Binding

```heex
<!-- Click event -->
<button phx-click="delete" phx-value-id={post.id}>Delete</button>

<!-- Form submission -->
<form phx-submit="save">
  <input type="text" name="post[title]" />
  <button type="submit">Save</button>
</form>

<!-- Form validation (on change) -->
<form phx-change="validate">
  <input type="text" name="post[title]" />
</form>

<!-- Target specific component -->
<form phx-submit="save" phx-target={@myself}>
  <!-- Targets FormComponent instead of parent -->
</form>
```

## Socket State Management

### Assigning Data

```elixir
# Single assignment
socket = assign(socket, :posts, Blog.list_posts())

# Multiple assignments
socket = assign(socket, posts: Blog.list_posts(), page_title: "Posts")

# Computed assignment
socket = assign(socket, :total_posts, length(socket.assigns.posts))
```

### Accessing Data in Templates

```heex
<!-- Direct access -->
<%= @posts %>

<!-- With pattern matching -->
<%= case @posts do
  [] -> "No posts"
  posts -> length(posts)
end %>

<!-- Safe navigation -->
<%= @post.user.email || "Unknown Author" %>
```

## Lifecycle Hooks

### Mount
Called when component is first loaded:

```elixir
@impl true
def mount(_params, _session, socket) do
  # Load initial data
  {:ok, assign(socket, :posts, Blog.list_posts())}
end
```

### Handle Params
Called when URL params change:

```elixir
@impl true
def handle_params(%{"id" => id}, _url, socket) do
  post = Blog.get_post!(id)
  {:noreply, assign(socket, :post, post)}
end
```

### Handle Event
Called on user interaction:

```elixir
@impl true
def handle_event("delete", %{"id" => id}, socket) do
  Blog.delete_post(Blog.get_post!(id))
  {:noreply, socket}
end
```

### Handle Info
Called on message from other processes:

```elixir
@impl true
def handle_info({:post_created, post}, socket) do
  posts = [post | socket.assigns.posts]
  {:noreply, assign(socket, :posts, posts)}
end
```

## Best Practices

### 1. Preload Associations

Avoid N+1 queries by preloading data:

```elixir
def mount(_params, _session, socket) do
  posts =
    Post
    |> preload([:user, :comments])
    |> Repo.all()

  {:ok, assign(socket, :posts, posts)}
end
```

### 2. Separate Concerns

Keep components focused and delegate to contexts:

```elixir
# Good: Delegate to context
@impl true
def handle_event("save", %{"post" => params}, socket) do
  case Blog.create_post(params) do
    {:ok, post} -> {:noreply, assign(socket, :post, post)}
    {:error, changeset} -> {:noreply, put_flash(socket, :error, "Error")}
  end
end

# Avoid: Business logic in component
@impl true
def handle_event("save", %{"post" => params}, socket) do
  post = %Post{} |> Post.changeset(params)
  # ...
end
```

### 3. Use Temporary Assigns for Large Data

For large lists, use temporary assigns:

```elixir
def mount(_params, _session, socket) do
  {:ok,
   socket
   |> assign(:posts, [])
   |> stream(:posts, Blog.list_posts())}
end
```

### 4. Handle Errors Gracefully

```elixir
@impl true
def handle_params(%{"id" => id}, _url, socket) do
  case Blog.get_post(id) do
    nil ->
      {:noreply, push_redirect(socket, to: "/blog/posts")}
    post ->
      {:noreply, assign(socket, :post, post)}
  end
end
```

### 5. Secure User Input

Always validate and sanitize user input:

```elixir
@impl true
def handle_event("save", %{"post" => params}, socket) do
  # Blog.create_post validates and sanitizes
  case Blog.create_post(params) do
    {:ok, post} -> # ...
    {:error, changeset} -> # ...
  end
end
```

## Testing LiveView Components

### Test Mount

```elixir
test "mounts and displays posts", %{conn: conn} do
  {:ok, view, _html} = live(conn, "/blog/posts")

  assert render(view) =~ "Blog Posts"
end
```

### Test Events

```elixir
test "deletes post", %{conn: conn} do
  post = create_post()
  {:ok, view, _html} = live(conn, "/blog/posts")

  assert render_click(view, "delete", %{"id" => post.id}) =~ ""
end
```

### Test Navigation

```elixir
test "navigates to new post form", %{conn: conn} do
  {:ok, view, _html} = live(conn, "/blog/posts")

  assert has_element?(view, "a[href*=\"/blog/posts/new\"]")
end
```

## Common Patterns

### Real-time List Updates

```elixir
# Parent component
@impl true
def handle_info({FormComponent, {:saved, post}}, socket) do
  posts = [post | Enum.reject(socket.assigns.posts, &(&1.id == post.id))]
  {:noreply, assign(socket, :posts, posts)}
end

# Child component
defp notify_parent(msg), do: send(self(), {__MODULE__, msg})
```

### Authentication Check

```elixir
def mount(_params, %{"user_id" => user_id}, socket) do
  {:ok, assign(socket, :current_user_id, user_id)}
end

def mount(_params, _session, socket) do
  {:noreply, redirect(socket, to: "/users/log_in")}
end
```

### Flash Messages

```elixir
{:noreply,
 socket
 |> put_flash(:info, "Post created successfully")
 |> push_redirect(to: "/blog/posts")}

{:noreply,
 socket
 |> put_flash(:error, "Something went wrong")
 |> push_patch(to: socket.assigns.return_to)}
```

## Advanced Features

### Broadcasting to All Users

```elixir
def create_post(attrs) do
  case Repo.insert(changeset) do
    {:ok, post} ->
      OmegasiteWeb.Endpoint.broadcast!("posts", "new_post", %{post: post})
      {:ok, post}
    error -> error
  end
end

# In component
@impl true
def mount(_params, _session, socket) do
  if connected?(socket) do
    OmegasiteWeb.Endpoint.subscribe("posts")
  end

  {:ok, socket}
end

@impl true
def handle_info(%{"event" => "new_post", "payload" => %{post: post}}, socket) do
  posts = [post | socket.assigns.posts]
  {:noreply, assign(socket, :posts, posts)}
end
```

### Debouncing User Input

```elixir
@impl true
def handle_event("search", %{"q" => query}, socket) do
  {:noreply,
   socket
   |> assign(:search_query, query)
   |> assign(:search_timer, schedule_search())}
end

def handle_info(:search_timeout, socket) do
  results = Blog.search(socket.assigns.search_query)
  {:noreply, assign(socket, :results, results)}
end

defp schedule_search() do
  Process.send_after(self(), :search_timeout, 300)
end
```

## Troubleshooting

### Component Not Updating

**Problem**: Changes not appearing in browser

**Solution**: Check WebSocket connection and ensure `connected?(socket)` is true

### Event Not Firing

**Problem**: `phx-click` not working

**Solution**: Verify event handler exists and ensure component ID is unique

### State Lost on Refresh

**Problem**: Data disappears after page refresh

**Solution**: Reload data in `mount/3` or persist to database

## Resources

- [Phoenix LiveView Guide](https://hexdocs.pm/phoenix_live_view/welcome.html)
- [HEEx Templates](https://hexdocs.pm/phoenix_live_view/Phoenix.LiveView.Helpers.html)
- [Testing LiveView](https://hexdocs.pm/phoenix_live_view/Phoenix.LiveViewTest.html)
