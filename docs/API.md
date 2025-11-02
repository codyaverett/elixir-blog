# API Documentation

## Overview

Omegasite provides a server-side API through Ecto contexts. All business logic is centralized in context modules (`Omegasite.Blog`, `Omegasite.Accounts`) for easy integration with web layers or external APIs.

## Omegasite.Blog Context

The Blog context handles all blog-related operations: posts, categories, and comments.

### Post Operations

#### list_posts()
Returns all posts without filtering.

```elixir
Blog.list_posts()
```

**Returns**: `[%Post{}, ...]`

**Example**:
```elixir
iex> Blog.list_posts()
[
  %Post{id: 1, title: "First Post", slug: "first-post", ...},
  %Post{id: 2, title: "Second Post", slug: "second-post", ...}
]
```

#### list_published_posts()
Returns only posts with `published_at` timestamp set.

```elixir
Blog.list_published_posts()
```

**Returns**: `[%Post{}, ...]` - ordered by published_at descending

**Example**:
```elixir
iex> Blog.list_published_posts()
[%Post{published_at: ~N[2024-11-02 10:00:00]}, ...]
```

#### get_post!(id)
Fetches a single post by ID. Raises if not found.

```elixir
Blog.get_post!(post_id)
```

**Parameters**:
- `id` (integer) - Post ID

**Returns**: `%Post{}` or raises `Ecto.NoResultsError`

**Example**:
```elixir
iex> Blog.get_post!(1)
%Post{id: 1, title: "My Post", ...}

iex> Blog.get_post!(999)
** (Ecto.NoResultsError) expected at least one result but got none in query
```

#### get_post_by_slug!(slug)
Fetches a post by URL-friendly slug. Raises if not found.

```elixir
Blog.get_post_by_slug!(slug)
```

**Parameters**:
- `slug` (string) - URL-friendly identifier

**Returns**: `%Post{}` or raises `Ecto.NoResultsError`

**Example**:
```elixir
iex> Blog.get_post_by_slug!("my-first-post")
%Post{id: 1, title: "My First Post", slug: "my-first-post", ...}
```

#### create_post(attrs)
Creates a new post with validation.

```elixir
Blog.create_post(attrs)
```

**Parameters**:
- `attrs` (map) - Post attributes

**Required attributes**:
- `title` (string) - Post title
- `slug` (string) - URL-friendly identifier
- `body` (string) - Post content
- `excerpt` (string) - Short summary
- `featured_image` (string) - Image URL
- `user_id` (integer) - Author user ID

**Optional attributes**:
- `published_at` (datetime) - Publication date

**Returns**: `{:ok, %Post{}}` or `{:error, %Ecto.Changeset{}}`

**Example**:
```elixir
iex> Blog.create_post(%{
  "title" => "My New Post",
  "slug" => "my-new-post",
  "body" => "Post content",
  "excerpt" => "Short excerpt",
  "featured_image" => "https://example.com/image.jpg",
  "published_at" => DateTime.utc_now(),
  "user_id" => 1
})
{:ok, %Post{id: 3, ...}}

iex> Blog.create_post(%{"title" => ""})
{:error, %Ecto.Changeset{valid?: false, errors: [title: {"can't be blank", ...}]}}
```

#### update_post(post, attrs)
Updates an existing post.

```elixir
Blog.update_post(post, attrs)
```

**Parameters**:
- `post` (%Post{}) - Post to update
- `attrs` (map) - Updated attributes

**Returns**: `{:ok, %Post{}}` or `{:error, %Ecto.Changeset{}}`

**Example**:
```elixir
iex> Blog.update_post(post, %{"title" => "Updated Title"})
{:ok, %Post{id: 1, title: "Updated Title", ...}}
```

#### delete_post(post)
Deletes a post and associated comments.

```elixir
Blog.delete_post(post)
```

**Parameters**:
- `post` (%Post{}) - Post to delete

**Returns**: `{:ok, %Post{}}` or `{:error, %Ecto.Changeset{}}`

**Example**:
```elixir
iex> Blog.delete_post(post)
{:ok, %Post{id: 1, ...}}
```

#### change_post(post, attrs)
Returns a changeset for post changes (without persisting).

```elixir
Blog.change_post(post)
Blog.change_post(post, attrs)
```

**Parameters**:
- `post` (%Post{}) - Post to change
- `attrs` (map, optional) - Changes to apply

**Returns**: `%Ecto.Changeset{}`

**Example**:
```elixir
iex> Blog.change_post(post, %{"title" => "New Title"})
%Ecto.Changeset{
  valid?: true,
  data: %Post{},
  changes: %{"title" => "New Title"},
  ...
}
```

### Category Operations

#### list_categories()
Returns all categories.

```elixir
Blog.list_categories()
```

**Returns**: `[%Category{}, ...]`

#### get_category!(id)
Fetches a single category by ID.

```elixir
Blog.get_category!(id)
```

**Parameters**:
- `id` (integer) - Category ID

**Returns**: `%Category{}` or raises `Ecto.NoResultsError`

#### create_category(attrs)
Creates a new category.

```elixir
Blog.create_category(attrs)
```

**Parameters**:
- `attrs` (map) - Category attributes

**Required attributes**:
- `name` (string) - Category name
- `slug` (string) - URL-friendly identifier
- `description` (text) - Category description

**Returns**: `{:ok, %Category{}}` or `{:error, %Ecto.Changeset{}}`

**Example**:
```elixir
iex> Blog.create_category(%{
  "name" => "Elixir",
  "slug" => "elixir",
  "description" => "Articles about Elixir"
})
{:ok, %Category{id: 1, ...}}
```

#### update_category(category, attrs)
Updates a category.

```elixir
Blog.update_category(category, attrs)
```

**Returns**: `{:ok, %Category{}}` or `{:error, %Ecto.Changeset{}}`

#### delete_category(category)
Deletes a category.

```elixir
Blog.delete_category(category)
```

**Returns**: `{:ok, %Category{}}` or `{:error, %Ecto.Changeset{}}`

#### change_category(category, attrs)
Returns a changeset for category changes.

```elixir
Blog.change_category(category, attrs)
```

**Returns**: `%Ecto.Changeset{}`

### Comment Operations

#### list_comments(post_id)
Returns all comments for a specific post.

```elixir
Blog.list_comments(post_id)
```

**Parameters**:
- `post_id` (integer) - Post ID

**Returns**: `[%Comment{}, ...]` - ordered by inserted_at descending

**Example**:
```elixir
iex> Blog.list_comments(1)
[
  %Comment{id: 1, body: "Great post!", ...},
  %Comment{id: 2, body: "Thanks for sharing", ...}
]
```

#### get_comment!(id)
Fetches a single comment by ID.

```elixir
Blog.get_comment!(id)
```

**Parameters**:
- `id` (integer) - Comment ID

**Returns**: `%Comment{}` or raises `Ecto.NoResultsError`

#### create_comment(attrs)
Creates a new comment.

```elixir
Blog.create_comment(attrs)
```

**Parameters**:
- `attrs` (map) - Comment attributes

**Required attributes**:
- `body` (text) - Comment content
- `user_id` (integer) - Author user ID
- `post_id` (integer) - Related post ID

**Returns**: `{:ok, %Comment{}}` or `{:error, %Ecto.Changeset{}}`

**Example**:
```elixir
iex> Blog.create_comment(%{
  "body" => "Great article!",
  "user_id" => 1,
  "post_id" => 1
})
{:ok, %Comment{id: 1, ...}}
```

#### update_comment(comment, attrs)
Updates a comment.

```elixir
Blog.update_comment(comment, attrs)
```

**Returns**: `{:ok, %Comment{}}` or `{:error, %Ecto.Changeset{}}`

#### delete_comment(comment)
Deletes a comment.

```elixir
Blog.delete_comment(comment)
```

**Returns**: `{:ok, %Comment{}}` or `{:error, %Ecto.Changeset{}}`

#### change_comment(comment, attrs)
Returns a changeset for comment changes.

```elixir
Blog.change_comment(comment, attrs)
```

**Returns**: `%Ecto.Changeset{}`

## Omegasite.Accounts Context

The Accounts context handles user authentication and management.

### User Operations

#### register_user(attrs)
Creates a new user account with validation.

```elixir
Accounts.register_user(attrs)
```

**Parameters**:
- `attrs` (map) - User attributes

**Required attributes**:
- `email` (string) - User email
- `password` (string) - Min 12 characters

**Returns**: `{:ok, %User{}}` or `{:error, %Ecto.Changeset{}}`

**Example**:
```elixir
iex> Accounts.register_user(%{
  "email" => "user@example.com",
  "password" => "secure_password_here"
})
{:ok, %User{id: 1, email: "user@example.com", ...}}
```

#### get_user!(id)
Fetches a user by ID.

```elixir
Accounts.get_user!(id)
```

**Parameters**:
- `id` (integer) - User ID

**Returns**: `%User{}` or raises `Ecto.NoResultsError`

#### get_user_by_email(email)
Fetches a user by email (case-insensitive).

```elixir
Accounts.get_user_by_email(email)
```

**Parameters**:
- `email` (string) - User email

**Returns**: `%User{}` or `nil`

#### authenticate_user(email, password)
Validates email and password.

```elixir
Accounts.authenticate_user(email, password)
```

**Parameters**:
- `email` (string) - User email
- `password` (string) - Plain text password

**Returns**: `{:ok, %User{}}` or `{:error, "Invalid email or password"}`

**Example**:
```elixir
iex> Accounts.authenticate_user("user@example.com", "correct_password")
{:ok, %User{id: 1, ...}}

iex> Accounts.authenticate_user("user@example.com", "wrong_password")
{:error, "Invalid email or password"}
```

## Error Handling

All context functions follow Elixir patterns for error handling:

### {:ok, data} Tuple

```elixir
case Blog.create_post(attrs) do
  {:ok, post} ->
    # Post created successfully
    post

  {:error, changeset} ->
    # Validation errors
    changeset.errors
    # => [title: {"can't be blank", [validation: :required]}]
end
```

### Exceptions

Functions ending with `!` raise exceptions:

```elixir
# Raises Ecto.NoResultsError if not found
post = Blog.get_post!(999)

# Raises Ecto.ConstraintError if constraint violated
Blog.create_post(%{})
```

## Usage Examples

### Create a Blog Post

```elixir
defmodule MyApp.PostCreator do
  alias Omegasite.{Blog, Accounts}

  def create_authored_post(user_email, post_attrs) do
    with {:ok, user} <- Accounts.get_user_by_email(user_email),
         {:ok, post} <- Blog.create_post(Map.put(post_attrs, "user_id", user.id)) do
      {:ok, post}
    else
      nil -> {:error, "User not found"}
      error -> error
    end
  end
end
```

### Get Post with Comments

```elixir
post = Blog.get_post!(post_id)
comments = Blog.list_comments(post_id)

# Or manually preload
post =
  Post
  |> preload(:comments)
  |> Repo.get!(post_id)
```

### Search Posts

```elixir
defmodule Blog do
  def search_posts(query) do
    Post
    |> where([p], ilike(p.title, ^"%#{query}%"))
    |> Repo.all()
  end
end
```

### Batch Operations

```elixir
posts = Blog.list_posts()

Enum.each(posts, fn post ->
  Blog.update_post(post, %{"published_at" => DateTime.utc_now()})
end)
```

## Validation

All schemas include validation in their changesets:

```elixir
defmodule Post do
  schema "posts" do
    field :title, :string
    field :slug, :string
  end

  def changeset(post, attrs) do
    post
    |> cast(attrs, [:title, :slug, :body, :excerpt, :featured_image, :published_at, :user_id])
    |> validate_required([:title, :slug, :body, :excerpt, :featured_image, :published_at, :user_id])
    |> unique_constraint(:slug)
  end
end
```

## Pagination (Future Enhancement)

For large datasets, implement pagination:

```elixir
def list_posts(page: 1, per_page: 20) do
  offset = (page - 1) * per_page

  from(p in Post,
    limit: ^per_page,
    offset: ^offset,
    order_by: [desc: p.inserted_at]
  )
  |> Repo.all()
end
```

## Performance Tips

1. **Preload associations**: Avoid N+1 queries
2. **Limit results**: Use `limit()` for large tables
3. **Index lookups**: Slug and user_id columns are indexed
4. **Cache results**: For frequently accessed data
5. **Use fragments**: For complex queries

## Related Documentation

- [Database Schema](./DATABASE.md) - Field types and constraints
- [Architecture](./ARCHITECTURE.md) - Context organization
- [Development](./DEVELOPMENT.md) - Testing patterns
