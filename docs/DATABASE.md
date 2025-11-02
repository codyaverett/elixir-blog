# Database Schema

## Overview

Omegasite uses PostgreSQL as the primary database, managed through Ecto ORM. The schema supports user authentication, blog post management, categories, and real-time comments.

## Tables

### users

Stores user account information.

| Column | Type | Constraints | Description |
|--------|------|-------------|-------------|
| id | bigint | PRIMARY KEY | Unique user identifier |
| email | varchar | NOT NULL, UNIQUE | User email address |
| hashed_password | varchar | NOT NULL | Bcrypt hashed password |
| confirmed_at | timestamp | | Email confirmation timestamp |
| inserted_at | timestamp | NOT NULL | Account creation time |
| updated_at | timestamp | NOT NULL | Last update time |

**Indexes**:
- `users_email_index` - On `email` for authentication

**Relationships**:
- Has many `posts` (author)
- Has many `comments` (author)

**Sample Data**:
```sql
INSERT INTO users (email, hashed_password, confirmed_at, inserted_at, updated_at)
VALUES ('user@example.com', '$2b$12$...', NOW(), NOW(), NOW());
```

### posts

Stores blog post content.

| Column | Type | Constraints | Description |
|--------|------|-------------|-------------|
| id | bigint | PRIMARY KEY | Unique post identifier |
| user_id | bigint | FOREIGN KEY | Post author |
| title | varchar | NOT NULL | Post title |
| slug | varchar | NOT NULL, UNIQUE | URL-friendly identifier |
| excerpt | text | NOT NULL | Short summary |
| body | text | NOT NULL | Full content |
| featured_image | varchar | | URL to featured image |
| published_at | timestamp | | Publication timestamp (NULL = draft) |
| inserted_at | timestamp | NOT NULL | Creation time |
| updated_at | timestamp | NOT NULL | Last update time |

**Indexes**:
- `posts_user_id_index` - Foreign key lookup
- `posts_slug_index` - URL-friendly lookup
- `posts_published_at_index` - For listing published posts

**Relationships**:
- Belongs to `users` (author)
- Has many `comments` (cascading delete)
- Has many `categories` through `post_categories`

**Sample Data**:
```sql
INSERT INTO posts (user_id, title, slug, excerpt, body, featured_image, published_at, inserted_at, updated_at)
VALUES (
  1,
  'Getting Started with Elixir',
  'getting-started-with-elixir',
  'Learn the basics of Elixir programming',
  'Elixir is a dynamic, functional language...',
  'https://example.com/image.jpg',
  NOW(),
  NOW(),
  NOW()
);
```

### categories

Stores blog post categories for organization.

| Column | Type | Constraints | Description |
|--------|------|-------------|-------------|
| id | bigint | PRIMARY KEY | Unique category identifier |
| name | varchar | NOT NULL | Category name |
| slug | varchar | NOT NULL, UNIQUE | URL-friendly identifier |
| description | text | | Category description |
| inserted_at | timestamp | NOT NULL | Creation time |
| updated_at | timestamp | NOT NULL | Last update time |

**Indexes**:
- `categories_slug_index` - URL-friendly lookup

**Relationships**:
- Has many `posts` through `post_categories`

**Sample Data**:
```sql
INSERT INTO categories (name, slug, description, inserted_at, updated_at)
VALUES (
  'Elixir',
  'elixir',
  'Articles about Elixir programming',
  NOW(),
  NOW()
);
```

### post_categories

Join table for many-to-many relationship between posts and categories.

| Column | Type | Constraints | Description |
|--------|------|-------------|-------------|
| post_id | bigint | FOREIGN KEY | Reference to post |
| category_id | bigint | FOREIGN KEY | Reference to category |

**Indexes**:
- `post_categories_post_id_index` - Lookup posts by category
- `post_categories_category_id_index` - Lookup categories by post

**Constraints**:
- Composite primary key on (post_id, category_id)
- Foreign key constraint on post_id (cascading delete)
- Foreign key constraint on category_id (cascading delete)

**Sample Data**:
```sql
INSERT INTO post_categories (post_id, category_id)
VALUES (1, 1);  -- Post 1 is in Category 1
```

### comments

Stores user comments on posts.

| Column | Type | Constraints | Description |
|--------|------|-------------|-------------|
| id | bigint | PRIMARY KEY | Unique comment identifier |
| user_id | bigint | FOREIGN KEY | Comment author |
| post_id | bigint | FOREIGN KEY | Related post |
| body | text | NOT NULL | Comment content |
| inserted_at | timestamp | NOT NULL | Creation time |
| updated_at | timestamp | NOT NULL | Last update time |

**Indexes**:
- `comments_user_id_index` - Lookup comments by user
- `comments_post_id_index` - Lookup comments by post

**Relationships**:
- Belongs to `users` (author)
- Belongs to `posts` (parent)

**Sample Data**:
```sql
INSERT INTO comments (user_id, post_id, body, inserted_at, updated_at)
VALUES (
  2,
  1,
  'Great article! Looking forward to more.',
  NOW(),
  NOW()
);
```

## Authentication Tables

### users_tokens

Stores authentication tokens for password reset and email confirmation.

| Column | Type | Constraints | Description |
|--------|------|-------------|-------------|
| id | bigint | PRIMARY KEY | Unique token identifier |
| user_id | bigint | FOREIGN KEY | Token owner |
| token | binary | NOT NULL, UNIQUE | Token hash |
| context | varchar | NOT NULL | Token purpose |
| sent_to | varchar | | Email it was sent to |
| inserted_at | timestamp | NOT NULL | Creation time |

**Contexts**:
- `confirm` - Email confirmation
- `reset_password` - Password reset

**Relationships**:
- Belongs to `users`

## ER Diagram

```
┌──────────────┐
│    users     │
├──────────────┤
│ id (PK)      │
│ email        │
│ password     │
│ confirmed_at │
└──────────────┘
      │
      ├─────────────────────────────────┐
      │                                 │
      │ (1:N)                          │ (1:N)
      ↓                                 ↓
┌──────────────┐                ┌──────────────┐
│    posts     │                │   comments   │
├──────────────┤                ├──────────────┤
│ id (PK)      │                │ id (PK)      │
│ user_id (FK) │───────────────→│ user_id (FK) │
│ title        │                │ post_id (FK) │
│ slug         │                │ body         │
│ body         │                └──────────────┘
│ published_at │
└──────────────┘
      │
      │ (M:N through post_categories)
      │
┌─────────────────────┐
│   post_categories   │
├─────────────────────┤
│ post_id (FK, PK)    │
│ category_id (FK, PK)│
└─────────────────────┘
      │
      │
      ↓
┌──────────────┐
│  categories  │
├──────────────┤
│ id (PK)      │
│ name         │
│ slug         │
│ description  │
└──────────────┘
```

## Query Patterns

### Find Posts with Authors and Comments

```elixir
from p in Post,
  preload: [user: u, comments: c],
  where: p.published_at < ^now,
  order_by: [desc: p.published_at]
```

### Find Posts by Category

```elixir
from p in Post,
  join: c in Category,
  on: c.id in fragment(
    "SELECT category_id FROM post_categories WHERE post_id = ?",
    p.id
  ),
  where: c.slug == ^slug,
  select: p
```

### Find Recent Comments on a Post

```elixir
from c in Comment,
  where: c.post_id == ^post_id,
  preload: :user,
  order_by: [desc: c.inserted_at],
  limit: 50
```

### Find User Activity

```elixir
from p in Post,
  where: p.user_id == ^user_id,
  order_by: [desc: p.published_at],
  select: p
```

## Migrations

Migrations are stored in `priv/repo/migrations/` and are applied in order by timestamp.

### Running Migrations

```bash
# Run all pending migrations
mix ecto.migrate

# Rollback last migration
mix ecto.rollback

# Rollback to specific migration
mix ecto.rollback --to 20251102080349

# View migration status
mix ecto.migrations
```

### Creating New Migrations

```bash
# Generate blank migration
mix ecto.gen.migration migration_name

# Generate with schema
mix ecto.gen.migration add_field_to_table
```

## Data Integrity

### Constraints

- **Primary Keys**: All tables have `id` primary key
- **Foreign Keys**: All relationships enforce referential integrity
- **Unique Constraints**: `users.email`, `posts.slug`, `categories.slug`
- **Not Null**: All required fields marked NOT NULL
- **Cascading Delete**: Deleting post/category removes relationships

### Validation Rules

- **Users**: Email must be valid, password min 12 characters
- **Posts**: Title and slug required, slug must be unique
- **Categories**: Name and slug required and unique
- **Comments**: Body required, references valid post and user

## Performance Considerations

### Indexes

- Foreign key columns indexed for joins
- Slug columns indexed for URL lookups
- `published_at` indexed for listing published posts
- Composite indexes on frequently joined columns

### Query Optimization

1. **Preload** associations to avoid N+1 queries
2. **Limit** result sets for large tables
3. **Select** only needed columns when possible
4. **Cache** frequently accessed data

## Backup & Recovery

### Backup PostgreSQL

```bash
# Backup entire database
pg_dump omegasite_dev > backup.sql

# Backup with Docker
docker-compose exec postgres pg_dump -U postgres omegasite_dev > backup.sql
```

### Restore from Backup

```bash
# Restore database
psql omegasite_dev < backup.sql

# Restore with Docker
docker-compose exec -T postgres psql -U postgres omegasite_dev < backup.sql
```

## Development Data

To seed development data:

```elixir
# In priv/repo/seeds.exs
alias Omegasite.Repo
alias Omegasite.Accounts
alias Omegasite.Blog

# Create user
{:ok, user} = Accounts.register_user(%{
  email: "test@example.com",
  password: "password123"
})

# Create category
{:ok, category} = Blog.create_category(%{
  name: "Elixir",
  slug: "elixir",
  description: "Elixir programming articles"
})

# Create post
{:ok, post} = Blog.create_post(%{
  user_id: user.id,
  title: "Getting Started",
  slug: "getting-started",
  excerpt: "Begin your journey",
  body: "Full content here",
  published_at: DateTime.now!("Etc/UTC")
})
```

Run with: `mix ecto.seed`
