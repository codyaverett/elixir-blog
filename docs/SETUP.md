# Setup & Installation Guide

## Prerequisites

### System Requirements
- **Elixir**: 1.12 or later
- **Erlang**: 24 or later
- **Node.js**: 16 or later (for asset bundling)
- **PostgreSQL**: 12 or later

### Package Installation

#### macOS (using Homebrew)
```bash
brew install elixir erlang node postgresql
```

#### Ubuntu/Debian
```bash
sudo apt-get install elixir erlang nodejs postgresql postgresql-contrib
```

#### Development Dependencies
- Mix (comes with Elixir)
- Hex (Elixir package manager)

## Local Development Setup

### 1. Clone or Initialize the Project

```bash
cd /path/to/omegasite
```

### 2. Install Dependencies

```bash
# Install Elixir/Mix dependencies
mix deps.get

# Install Node.js dependencies for assets
cd assets && npm install && cd ..
```

### 3. Create and Configure Database

```bash
# Create database
mix ecto.create

# Run migrations
mix ecto.migrate
```

### 4. Create Database Schema (from migrations)

The following migrations will be automatically run:
- `*_create_users_auth_tables.exs` - User authentication tables
- `*_create_posts.exs` - Blog posts table
- `*_create_categories.exs` - Categories table
- `*_create_comments.exs` - Comments table
- `*_create_post_categories.exs` - Posts-Categories join table

### 5. Start the Development Server

```bash
mix phx.server
```

The application will be available at `http://localhost:4000`

## Configuration

### Environment Files

Create a `.env` file in the project root (optional, for local development):

```env
DATABASE_URL=ecto://postgres:postgres@localhost/omegasite_dev
SECRET_KEY_BASE=your-secret-key-here
PHX_HOST=localhost
```

### Database Configuration

**Development** (`config/dev.exs`):
```elixir
config :omegasite, Omegasite.Repo,
  username: "postgres",
  password: "postgres",
  hostname: "localhost",
  database: "omegasite_dev",
  pool_size: 10
```

**Test** (`config/test.exs`):
```elixir
config :omegasite, Omegasite.Repo,
  username: "postgres",
  password: "postgres",
  hostname: "localhost",
  database: "omegasite_test",
  pool: Ecto.Adapters.SQL.Sandbox,
  pool_size: 10
```

**Production** (`config/runtime.exs`):
```elixir
# Uses DATABASE_URL from environment
config :omegasite, Omegasite.Repo,
  ssl: true,
  url: System.get_env("DATABASE_URL"),
  pool_size: String.to_integer(System.get_env("POOL_SIZE") || "10")
```

### Secret Key Generation

Generate a new secret key for production:

```bash
mix phx.gen.secret
```

## Docker Setup

### Quick Start with Docker Compose

```bash
# Build and start containers
docker-compose up --build

# Verify the app is running
curl http://localhost:4000

# Stop containers
docker-compose down

# View logs
docker-compose logs -f app
```

### What Docker Provides

- **app**: Phoenix application (port 4000)
- **postgres**: PostgreSQL database (port 5432)

### Docker Environment Variables

Set in `docker-compose.yml`:

```yaml
environment:
  DATABASE_URL: ecto://postgres:postgres@postgres:5432/omegasite_dev
  SECRET_KEY_BASE: your-secret-key
  PHX_SERVER: "true"
```

## First Run Checklist

- [ ] Dependencies installed (`mix deps.get`)
- [ ] Database created (`mix ecto.create`)
- [ ] Migrations run (`mix ecto.migrate`)
- [ ] Server started (`mix phx.server`)
- [ ] App accessible at `http://localhost:4000`
- [ ] Can navigate to `/users/register`
- [ ] Can create a new account
- [ ] Can access `/blog/posts` after login
- [ ] Can create a new blog post
- [ ] Can view and comment on posts

## Common Commands

### Database Management
```bash
# Create database
mix ecto.create

# Run migrations
mix ecto.migrate

# Rollback migrations
mix ecto.rollback

# View migration status
mix ecto.migrations

# Reset database (dev only!)
mix ecto.reset
```

### Development
```bash
# Start interactive shell with app loaded
iex -S mix phx.server

# Run tests
mix test

# Code formatting
mix format

# Static analysis
mix credo

# Check for deprecated code
mix dialyzer
```

### Asset Building
```bash
# Watch for changes and rebuild
mix phx.server  # automatically includes esbuild watcher

# Manual build
mix esbuild default

# Production build
mix assets.deploy
```

## Troubleshooting

### Database Connection Errors

**Error**: `(DBConnection.ConnectionError) tcp connect`

**Solution**:
1. Verify PostgreSQL is running: `psql --version`
2. Check database credentials in `config/dev.exs`
3. Ensure database exists: `createdb omegasite_dev`

### Port Already in Use

**Error**: `Address already in use`

**Solution**:
1. Change port in `config/dev.exs`: `http: [ip: {127, 0, 0, 1}, port: 4001]`
2. Or kill process using port 4000: `lsof -i :4000 | grep LISTEN | awk '{print $2}' | xargs kill`

### Dependency Issues

**Error**: `(RuntimeError) could not find executable esbuild`

**Solution**:
```bash
# Reinstall dependencies
mix deps.get

# Rebuild esbuild
mix esbuild.install
```

### Asset Compilation Errors

**Error**: `Module not found` or `SyntaxError`

**Solution**:
```bash
# Rebuild assets
cd assets && npm install && cd ..
mix esbuild default
```

## Next Steps

1. **Create an Account**: Visit `/users/register` to create your first user
2. **Create a Blog Post**: Navigate to `/blog/posts` and click "New Post"
3. **Read the Architecture Guide**: See `ARCHITECTURE.md` for system design details
4. **Check Development Guide**: See `DEVELOPMENT.md` for workflow instructions

## Getting Help

- **Phoenix Documentation**: https://hexdocs.pm/phoenix/
- **LiveView Documentation**: https://hexdocs.pm/phoenix_live_view/
- **Elixir Documentation**: https://elixir-lang.org/docs.html
- **Ecto Documentation**: https://hexdocs.pm/ecto/
