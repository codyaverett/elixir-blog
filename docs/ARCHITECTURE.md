# Architecture Guide

## System Overview

Omegasite follows Phoenix's recommended architecture patterns, with clear separation between business logic (contexts) and presentation (controllers/views/live components).

```
┌─────────────────────────────────────────────────────────┐
│                   User Browser                          │
└─────────────────────────────────────────────────────────┘
                           │
                    WebSocket & HTTP
                           │
┌─────────────────────────────────────────────────────────┐
│              Phoenix Endpoint & Router                  │
│                                                         │
│  - Route matching                                       │
│  - Live view mounting                                  │
│  - Plug pipeline execution                             │
└─────────────────────────────────────────────────────────┘
                           │
        ┌──────────────────┼──────────────────┐
        │                  │                  │
   Controllers        Live Views          Plugs
   (Static Pages)   (Interactive)    (Middleware)
        │                  │                  │
        └──────────────────┼──────────────────┘
                           │
┌─────────────────────────────────────────────────────────┐
│                   Contexts (Business Logic)             │
│                                                         │
│  - Omegasite.Blog        (Post, Comment, Category)     │
│  - Omegasite.Accounts    (User, UserToken)             │
│  - Omegasite.Mailer      (Email notifications)         │
└─────────────────────────────────────────────────────────┘
                           │
┌─────────────────────────────────────────────────────────┐
│            Database Access (Ecto Repo)                  │
│                                                         │
│  - Query building                                       │
│  - Schema validation                                    │
│  - Migration management                                │
└─────────────────────────────────────────────────────────┘
                           │
┌─────────────────────────────────────────────────────────┐
│              PostgreSQL Database                        │
└─────────────────────────────────────────────────────────┘
```

## Directory Structure

```
omegasite/
├── lib/
│   ├── omegasite/                    # Business logic (Contexts)
│   │   ├── accounts/                 # User management
│   │   │   ├── user.ex               # User schema
│   │   │   ├── user_token.ex         # Session tokens
│   │   │   └── user_notifier.ex      # Email notifications
│   │   │
│   │   ├── blog/                     # Blog content
│   │   │   ├── post.ex               # Post schema
│   │   │   ├── category.ex           # Category schema
│   │   │   ├── comment.ex            # Comment schema
│   │   │   └── post_category.ex      # Join table
│   │   │
│   │   ├── accounts.ex               # Accounts context
│   │   ├── blog.ex                   # Blog context
│   │   ├── mailer.ex                 # Email service
│   │   ├── repo.ex                   # Database interface
│   │   └── application.ex            # App supervision tree
│   │
│   └── omegasite_web/                # Web layer
│       ├── controllers/              # HTTP controllers
│       │   ├── page_controller.ex
│       │   ├── user_*.ex             # Auth controllers
│       │   └── ...
│       │
│       ├── live/                     # LiveView components
│       │   └── blog_live/
│       │       ├── index.ex          # Posts list
│       │       ├── index.html.heex
│       │       ├── show.ex           # Post detail
│       │       ├── show.html.heex
│       │       ├── form_component.ex # Post form
│       │       └── comment_component.ex
│       │
│       ├── views/                    # View modules
│       │   └── ...
│       │
│       ├── templates/                # HTML templates
│       │   ├── layout/
│       │   ├── page/
│       │   └── user_*/
│       │
│       ├── endpoint.ex               # Phoenix endpoint
│       ├── router.ex                 # Route definitions
│       ├── telemetry.ex              # Metrics & monitoring
│       ├── gettext.ex                # Internationalization
│       └── omegasite_web.ex          # Web module helpers
│
├── priv/
│   ├── repo/
│   │   ├── migrations/               # Database migrations
│   │   └── seeds.exs                 # Seed data
│   │
│   ├── static/                       # Static files
│   │   ├── images/
│   │   ├── favicon.ico
│   │   └── robots.txt
│   │
│   └── gettext/                      # Translation files
│
├── assets/                           # Frontend assets
│   ├── js/
│   │   └── app.js                    # Main JS entrypoint
│   ├── css/
│   │   ├── app.css
│   │   └── phoenix.css
│   └── package.json
│
├── config/                           # Configuration files
│   ├── config.exs                    # Shared config
│   ├── dev.exs                       # Development
│   ├── prod.exs                      # Production
│   ├── runtime.exs                   # Runtime config
│   └── test.exs                      # Test environment
│
├── test/                             # Test files
│   ├── support/                      # Test helpers
│   ├── omegasite/                    # Unit tests
│   └── omegasite_web/                # Integration tests
│
├── docs/                             # Documentation
├── mix.exs                           # Project definition
├── mix.lock                          # Dependency lock file
├── Dockerfile                        # Container definition
├── docker-compose.yml                # Container orchestration
└── README.md                         # Project overview
```

## Key Components

### 1. Contexts (Business Logic)

#### Omegasite.Blog Context
Handles all blog-related operations:

```elixir
# Core functions
Blog.list_posts()              # All posts
Blog.list_published_posts()    # Only published
Blog.get_post!(id)             # Single post
Blog.get_post_by_slug!(slug)   # Post by slug
Blog.create_post(attrs)        # Create post
Blog.update_post(post, attrs)  # Update post
Blog.delete_post(post)         # Delete post

Blog.list_categories()         # All categories
Blog.list_comments(post_id)    # Comments for post
```

#### Omegasite.Accounts Context
Manages user authentication and authorization:

```elixir
Accounts.register_user(attrs)        # Register
Accounts.get_user!(id)               # Fetch user
Accounts.get_user_by_email(email)    # Find user
Accounts.authenticate_user(email, password)
```

### 2. Schemas (Database Models)

#### Post Schema
```elixir
schema "posts" do
  field :title, :string
  field :slug, :string
  field :body, :string
  field :excerpt, :string
  field :featured_image, :string
  field :published_at, :naive_datetime

  belongs_to :user, User
  has_many :comments, Comment, on_delete: :delete_all
  many_to_many :categories, Category,
    join_through: PostCategory,
    on_delete: :delete_all

  timestamps()
end
```

#### Category Schema
```elixir
schema "categories" do
  field :name, :string
  field :slug, :string
  field :description, :text

  many_to_many :posts, Post,
    join_through: PostCategory,
    on_delete: :delete_all

  timestamps()
end
```

#### Comment Schema
```elixir
schema "comments" do
  field :body, :string

  belongs_to :user, User
  belongs_to :post, Post

  timestamps()
end
```

### 3. LiveView Components

#### BlogLive.Index
- **Purpose**: List, create, and edit blog posts
- **Routes**: `/blog/posts`, `/blog/posts/new`, `/blog/posts/:id/edit`
- **Features**:
  - Real-time post list updates
  - Inline post creation/editing
  - Delete posts with confirmation

#### BlogLive.Show
- **Purpose**: Display individual post with comments
- **Routes**: `/blog/posts/:id`
- **Features**:
  - Post content display
  - Real-time comments
  - Comment creation and deletion
  - Author-only edit link

#### FormComponent
- **Purpose**: Handle post form submission
- **Used by**: BlogLive.Index
- **Features**:
  - Form validation
  - Real-time validation feedback
  - Create and update operations

#### CommentComponent
- **Purpose**: Handle comment submission
- **Used by**: BlogLive.Show
- **Features**:
  - Comment form
  - Real-time comment creation
  - Requires authentication

## Request Flow Examples

### Creating a Blog Post

1. **User Action**: Click "New Post" at `/blog/posts`
2. **LiveView**: Route changes to `:new` action
3. **Index Component**: Renders FormComponent with empty Post
4. **User Submit**: Form submitted with post data
5. **FormComponent**: Validates data via `Blog.change_post/2`
6. **Handler**: `handle_event("save", ...)` triggered
7. **Context**: `Blog.create_post(post_params)` called
8. **Database**: Post inserted into `posts` table
9. **Response**: Flash message + parent notified
10. **Index Update**: Post list updated in real-time

### Adding a Comment

1. **User Action**: Submit comment on post detail page
2. **CommentComponent**: Receives comment data
3. **Handler**: `handle_event("save", ...)` triggered
4. **Context**: `Blog.create_comment(comment_params)` called
5. **Database**: Comment inserted into `comments` table
6. **Response**: Parent LiveView notified via `send(self(), {__MODULE__, {:saved, comment}})`
7. **Show Update**: Comment appears in real-time list

## Data Flow Patterns

### Database Changes

```
Context Function
    ↓
Changeset Validation
    ↓
Ecto.Repo.insert/update/delete
    ↓
PostgreSQL Database
    ↓
Result (ok/error tuple)
    ↓
LiveView Update
```

### Real-time Updates

```
User Action
    ↓
Event Handler (handle_event)
    ↓
Context Operation
    ↓
assign() update socket
    ↓
Browser Updates (WebSocket)
    ↓
User Sees Changes
```

## Module Organization

### Naming Conventions

- **Schemas**: `Omegasite.Blog.Post`, `Omegasite.Accounts.User`
- **Contexts**: `Omegasite.Blog`, `Omegasite.Accounts`
- **LiveViews**: `OmegasiteWeb.BlogLive.Index`, `OmegasiteWeb.BlogLive.Show`
- **Components**: `OmegasiteWeb.BlogLive.FormComponent`
- **Views/Templates**: `OmegasiteWeb.PageView`

### Module Responsibilities

| Module | Responsibility |
|--------|-----------------|
| Schema | Data structure and validation |
| Context | Query logic and transactions |
| LiveView | State management and events |
| Component | Reusable UI elements |
| View | Data transformation for rendering |
| Controller | HTTP request handling |

## Performance Considerations

### Eager Loading
For performance, use `preload` to avoid N+1 queries:

```elixir
# Avoid N+1 queries
Blog.get_post!(id)
  |> Repo.preload([:user, :comments])

# Or in context
def get_post!(id) do
  Post
  |> preload([:user, :comments])
  |> Repo.get!(id)
end
```

### Pagination
For large datasets, implement pagination:

```elixir
def list_posts(page: 1) do
  from(p in Post, limit: 10, offset: ^(10 * (page - 1)))
  |> Repo.all()
end
```

## Error Handling

### Pattern Matching
All context functions return standard tuples:

```elixir
case Blog.create_post(attrs) do
  {:ok, post} -> handle_success(post)
  {:error, changeset} -> handle_error(changeset)
end
```

### Changeset Errors
Validation errors are captured in Ecto changesets:

```elixir
%Ecto.Changeset{
  valid?: false,
  errors: [title: {"can't be blank", ...}]
}
```

## Testing Strategy

- **Unit Tests**: Test contexts and schemas
- **Integration Tests**: Test LiveView interactions
- **Fixtures**: Use test factories for data generation

See `test/support/fixtures/` for test data helpers.
