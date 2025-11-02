# Development Guide

## Development Workflow

This guide covers the recommended practices and tools for developing Omegasite.

## Getting Started

### Set Up Your Environment

```bash
# Clone the repository
git clone <repository-url>
cd omegasite

# Install dependencies
mix deps.get
cd assets && npm install && cd ..

# Create and migrate database
mix ecto.create
mix ecto.migrate

# Start development server
mix phx.server

# Alternatively, start with IEx for interactive shell
iex -S mix phx.server
```

### Development Server

The development server includes:
- **Hot code reload**: Changes automatically reload
- **Asset watcher**: CSS/JS rebuilds on save
- **Database watcher**: Migrations apply automatically
- **Error page**: Detailed error messages

## Coding Standards

### Elixir Style Guide

Follow the [Elixir Style Guide](https://github.com/lexdivad/elixir-style-guide):

```elixir
# Good: Clear, descriptive names
def get_published_posts_by_category(category_slug) do
  Post
  |> where([p], p.published_at < ^DateTime.now!("Etc/UTC"))
  |> join(:inner, [p], c in Category, on: p.id in fragment("..."))
  |> where([p, c], c.slug == ^category_slug)
  |> Repo.all()
end

# Bad: Unclear abbreviations
def get_posts(cat) do
  # ...
end
```

### Module Organization

```elixir
defmodule Omegasite.Blog do
  @moduledoc """
  The Blog context.
  """

  import Ecto.Query, warn: false
  alias Omegasite.Repo
  alias Omegasite.Blog.Post

  # Public API first
  @doc """
  Returns the list of posts.
  """
  def list_posts do
    Repo.all(Post)
  end

  # Private helpers last
  defp build_post_query do
    from(p in Post)
  end
end
```

### Documentation

Write documentation for public functions:

```elixir
@doc """
Creates a new blog post.

## Parameters
  * `attrs` - Map with post attributes (title, slug, body, etc.)

## Returns
  * `{:ok, post}` - Post created successfully
  * `{:error, changeset}` - Validation failed

## Examples

    iex> create_post(%{"title" => "My Post", "slug" => "my-post", ...})
    {:ok, %Post{}}

    iex> create_post(%{"title" => ""})
    {:error, #Ecto.Changeset{}}
"""
def create_post(attrs \\ %{}) do
  %Post{}
  |> Post.changeset(attrs)
  |> Repo.insert()
end
```

## Testing

### Running Tests

```bash
# Run all tests
mix test

# Run specific test file
mix test test/omegasite/blog_test.exs

# Run specific test
mix test test/omegasite/blog_test.exs:12

# Run tests matching pattern
mix test --only live_view

# Run with coverage
mix test --cover
```

### Writing Tests

```elixir
defmodule Omegasite.BlogTest do
  use ExUnit.Case
  doctest Omegasite.Blog

  alias Omegasite.Blog
  alias Omegasite.Blog.Post

  setup do
    {:ok, post: build_post()}
  end

  test "creates a post with valid attributes" do
    attrs = %{"title" => "Test", "slug" => "test", ...}
    assert {:ok, %Post{}} = Blog.create_post(attrs)
  end

  test "rejects invalid attributes" do
    attrs = %{"title" => ""}
    assert {:error, changeset} = Blog.create_post(attrs)
    assert changeset.errors[:title]
  end

  defp build_post do
    %Post{title: "Test", slug: "test"}
  end
end
```

### LiveView Tests

```elixir
defmodule OmegasiteWeb.BlogLive.IndexTest do
  use OmegasiteWeb.ConnCase

  import Phoenix.LiveViewTest

  test "displays list of posts", %{conn: conn} do
    {:ok, view, _html} = live(conn, "/blog/posts")

    assert render(view) =~ "Blog Posts"
  end
end
```

### Test Fixtures

Use fixtures in `test/support/fixtures/`:

```elixir
defmodule Omegasite.BlogFixtures do
  alias Omegasite.Blog

  def post_fixture(attrs \\ %{}) do
    {:ok, post} =
      attrs
      |> Enum.into(%{
        "title" => "Test Post",
        "slug" => "test-post",
        "body" => "Content",
        "excerpt" => "Short"
      })
      |> Blog.create_post()

    post
  end
end
```

## Code Quality Tools

### Format Code

```bash
# Format all files
mix format

# Check formatting
mix format --check-formatted
```

### Static Analysis with Credo

```bash
# Install credo
mix ecto.gen.migration add_credo

# Run analysis
mix credo

# Run with strict checks
mix credo --strict
```

### Type Checking with Dialyzer

```bash
# Create dialyzer cache
mix dialyzer --plt

# Run type checker
mix dialyzer
```

### Dependency Audit

```bash
# Check for security vulnerabilities
mix hex.audit
```

## Git Workflow

### Commit Messages

Use conventional commits:

```bash
# Feature
git commit -m "feat: add comment deletion for users"

# Bug fix
git commit -m "fix: correct slug generation for posts"

# Documentation
git commit -m "docs: update deployment guide"

# Testing
git commit -m "test: add tests for post creation"

# Refactoring
git commit -m "refactor: extract post query builder"
```

### Branch Naming

```bash
# Feature branches
feature/user-roles
feature/post-search

# Bug fix branches
bugfix/comment-deletion-error
bugfix/slug-uniqueness

# Release branches
release/0.2.0
```

### Pull Request Workflow

1. Create feature branch: `git checkout -b feature/my-feature`
2. Make changes and commit: `git commit -am "feat: description"`
3. Push to remote: `git push origin feature/my-feature`
4. Create pull request on GitHub
5. Request review
6. Address feedback
7. Merge when approved

## Database Migrations

### Creating Migrations

```bash
# Generate migration
mix ecto.gen.migration add_slug_to_posts

# Create with change callback
mix ecto.gen.migration rename_posts_title_to_name
```

### Writing Migrations

```elixir
defmodule Omegasite.Repo.Migrations.AddSlugToPosts do
  use Ecto.Migration

  def change do
    alter table(:posts) do
      add :slug, :string, null: false
      add :featured_image, :string
    end

    create unique_index(:posts, [:slug])
  end
end
```

### Running Migrations

```bash
# Run all pending
mix ecto.migrate

# Rollback one
mix ecto.rollback

# Rollback to specific version
mix ecto.rollback --to 20251102080432

# View status
mix ecto.migrations
```

## Interactive Development

### IEx Shell

```bash
# Start with app loaded
iex -S mix

# Reload changes
iex(1)> recompile()

# Access database
iex(1)> Omegasite.Repo.all(Omegasite.Blog.Post)

# Test functions
iex(1)> Omegasite.Blog.list_posts()
```

### Debug with IO.inspect

```elixir
def create_post(attrs) do
  attrs
  |> IO.inspect(label: "Received attrs")
  |> %Post{}
  |> Post.changeset(attrs)
  |> IO.inspect(label: "Changeset")
  |> Repo.insert()
  |> IO.inspect(label: "Insert result")
end
```

## Debugging

### Logger

```elixir
require Logger

def create_post(attrs) do
  Logger.debug("Creating post with: #{inspect(attrs)}")

  case Blog.create_post(attrs) do
    {:ok, post} ->
      Logger.info("Post created: #{post.id}")
      {:ok, post}

    {:error, changeset} ->
      Logger.warning("Post creation failed: #{inspect(changeset.errors)}")
      {:error, changeset}
  end
end
```

Configure logging in `config/dev.exs`:

```elixir
config :logger, :console,
  format: "[$level] $message\n",
  metadata: [:request_id, :user_id]
```

### Breakpoint Debugging

```elixir
# Add to code
require IEx; IEx.pry()

# Server will pause and open IEx shell
```

## Performance Profiling

### Benchmarking

```elixir
defmodule Omegasite.BenchBlog do
  def bench_list_posts do
    Benchee.run(%{
      "list_posts" => fn -> Omegasite.Blog.list_posts() end,
      "list_published_posts" => fn -> Omegasite.Blog.list_published_posts() end
    })
  end
end
```

### Query Performance

```elixir
# Check generated SQL
iex(1)> Post |> Repo.all() |> IO.inspect(limit: 1)

# Profile query
:fprof.apply(fn -> Omegasite.Blog.list_posts() end, [])
```

## Asset Development

### CSS/Tailwind

Edit `assets/css/app.css`:

```css
@tailwind base;
@tailwind components;
@tailwind utilities;

@layer components {
  .btn-primary {
    @apply px-4 py-2 bg-blue-600 text-white rounded hover:bg-blue-700;
  }
}
```

### JavaScript

Edit `assets/js/app.js`:

```javascript
import { createHooks } from "phoenix_live_view"
import * as topbar from "../vendor/topbar"

let liveSocket = new LiveSocket("/live", Socket, {
  hooks: createHooks(),
  params: {_csrf_token: csrfToken}
})
```

### Asset Building

```bash
# Development (automatic with mix phx.server)
mix esbuild default

# Production
mix esbuild default --minify
```

## IDE Configuration

### VS Code

Install extensions:
- [ElixirLS](https://marketplace.visualstudio.com/items?itemName=JakeBecker.elixir-ls)
- [mix Format](https://marketplace.visualstudio.com/items?itemName=anilabharop.mix-format)

`.vscode/settings.json`:
```json
{
  "[elixir]": {
    "editor.defaultFormatter": "JakeBecker.elixir-ls",
    "editor.formatOnSave": true
  }
}
```

### Vim/Neovim

Use [vim-elixir](https://github.com/elixir-editors/vim-elixir) plugin.

## Useful Commands

```bash
# Update dependencies
mix deps.update --all

# Compile project
mix compile

# Run linter
mix credo

# Check types
mix dialyzer

# Generate docs
mix docs

# Clean build artifacts
mix clean

# Remove locks and rebuild
mix clean && mix deps.get

# Check for unused imports
mix xref
```

## Development Tools

### Mix Tasks

Create custom tasks in `lib/mix/tasks/`:

```elixir
defmodule Mix.Tasks.Seed do
  use Mix.Task

  def run(_args) do
    Omegasite.Repo.transaction(fn ->
      # Seed data
    end)
  end
end
```

Run with: `mix seed`

### Makefile

Create a `Makefile` for common tasks:

```makefile
.PHONY: help setup test format lint

help:
	@echo "Available commands:"
	@echo "  make setup       - Setup development environment"
	@echo "  make test        - Run tests"
	@echo "  make format      - Format code"
	@echo "  make lint        - Run linter"

setup:
	mix deps.get
	cd assets && npm install && cd ..
	mix ecto.create
	mix ecto.migrate

test:
	mix test

format:
	mix format

lint:
	mix credo
```

Use with: `make test`

## Troubleshooting

### "Could not find compile module"

```bash
mix clean && mix compile
```

### Database locked

```bash
# Reset database
mix ecto.drop
mix ecto.create
mix ecto.migrate
```

### Asset not updating

```bash
# Stop server, restart esbuild
mix phx.server
```

### Module not found

```bash
# Ensure file is in correct location and follows naming conventions
# MyModule -> my_module.ex
# MyModule.Sub -> my_module/sub.ex
```

## Resources

- [Elixir Guide](https://elixir-lang.org/getting-started/)
- [Phoenix Guide](https://hexdocs.pm/phoenix/overview.html)
- [Ecto Guide](https://hexdocs.pm/ecto/getting-started.html)
- [Testing Guide](https://hexdocs.pm/phoenix/testing.html)
