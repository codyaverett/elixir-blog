# Deployment Guide

## Overview

Omegasite is designed for containerized deployment with Docker. This guide covers local Docker setup, production deployment options, and best practices.

## Docker Setup

### Project Structure for Docker

```
omegasite/
├── Dockerfile                  # Multi-stage build
├── docker-compose.yml          # Local development
├── .dockerignore               # Files to exclude
└── config/
    └── runtime.exs            # Environment-based config
```

### Dockerfile Overview

The Dockerfile uses a **multi-stage build** for optimized production images:

```dockerfile
# Stage 1: Build (large, includes Elixir/Node.js)
FROM elixir:1.17.3-alpine AS build

# Stage 2: Runtime (minimal, includes only runtime deps)
FROM alpine:3.20
```

**Benefits**:
- Smaller final image size
- Faster deployments
- Better security (no build tools in production)

### Building the Docker Image

```bash
# Build image locally
docker build -t omegasite:latest .

# Build with specific tag
docker build -t myregistry/omegasite:0.1.0 .

# View image details
docker images omegasite
```

### Running with Docker Compose

```bash
# Start all services
docker-compose up -d

# View logs
docker-compose logs -f app

# Stop services
docker-compose down

# Remove volumes (clears database!)
docker-compose down -v
```

#### docker-compose.yml Services

**PostgreSQL**:
```yaml
postgres:
  image: postgres:16-alpine
  environment:
    POSTGRES_PASSWORD: postgres
    POSTGRES_DB: omegasite_dev
  volumes:
    - postgres_data:/var/lib/postgresql/data
```

**App**:
```yaml
app:
  build: .
  environment:
    DATABASE_URL: ecto://postgres:postgres@postgres:5432/omegasite_dev
    SECRET_KEY_BASE: ${SECRET_KEY_BASE}
    PHX_SERVER: "true"
  ports:
    - "4000:4000"
```

## Production Deployment

### Environment Variables

Required for production (`config/runtime.exs`):

```bash
# Database
DATABASE_URL=ecto://user:password@host:5432/database_name

# Security
SECRET_KEY_BASE=generated_secret_key_here
PHX_HOST=yourdomain.com

# Server
PHX_SERVER=true
PORT=4000

# Optional: Email service
MAILGUN_API_KEY=your_api_key
MAILGUN_DOMAIN=your_domain
```

### Generate Secret Key

```bash
# Generate cryptographically secure key
mix phx.gen.secret
```

### Database Migrations in Production

Before starting app in production:

```bash
# Run migrations
mix ecto.migrate

# Or within release
bin/omegasite eval "Omegasite.Release.migrate()"
```

### Health Checks

The Docker image includes a health check endpoint:

```dockerfile
HEALTHCHECK --interval=30s --timeout=10s --start-period=5s --retries=3 \
  CMD bin/omegasite eval "Omegasite.Release.healthcheck()" || exit 1
```

This ensures Kubernetes/Orchestrators can detect unhealthy instances.

## Deployment Platforms

### Fly.io (Recommended for Elixir)

Fly.io is optimized for Elixir applications and Phoenix.

#### Setup

```bash
# Install flyctl
brew install flyctl

# Login
flyctl auth login

# Launch app
flyctl launch

# Follow prompts and create Postgres database
```

#### fly.toml Configuration

```toml
[app]
build = "dockerfile"
kill_signal = "SIGTERM"

[env]
DATABASE_URL = "postgresql://..."
SECRET_KEY_BASE = "generated-secret"
PHX_HOST = "yourdomain.fly.dev"

[[services]]
internal_port = 4000
protocol = "tcp"

[services.ports]
handlers = ["http"]
port = 80

[services.ports]
handlers = ["tls", "http"]
port = 443
```

#### Deploy Commands

```bash
# Deploy new version
flyctl deploy

# Check logs
flyctl logs

# Scale instances
flyctl scale count 3

# Set environment variables
flyctl secrets set KEY=value
```

### Docker Registry Deployment

For manual deployments to any Docker-capable platform:

```bash
# Login to registry
docker login myregistry.com

# Build and tag
docker build -t myregistry.com/omegasite:0.1.0 .

# Push to registry
docker push myregistry.com/omegasite:0.1.0

# Pull on deployment server
docker pull myregistry.com/omegasite:0.1.0

# Run
docker run -d \
  -e DATABASE_URL="ecto://..." \
  -e SECRET_KEY_BASE="..." \
  -p 4000:4000 \
  myregistry.com/omegasite:0.1.0
```

### Traditional VPS Deployment

For deployment to VPS/dedicated servers:

1. **Install Erlang/Elixir**:
```bash
sudo apt-get install erlang elixir
```

2. **Create Release**:
```bash
MIX_ENV=prod mix release
```

3. **Transfer Release**:
```bash
scp -r _build/prod/rel/omegasite user@server:/opt/
```

4. **Start Application**:
```bash
export DATABASE_URL="ecto://..."
export SECRET_KEY_BASE="..."
/opt/omegasite/bin/omegasite start
```

### Kubernetes Deployment

For large-scale deployments:

```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: omegasite
spec:
  replicas: 3
  selector:
    matchLabels:
      app: omegasite
  template:
    metadata:
      labels:
        app: omegasite
    spec:
      containers:
      - name: omegasite
        image: myregistry.com/omegasite:0.1.0
        ports:
        - containerPort: 4000
        env:
        - name: DATABASE_URL
          valueFrom:
            secretKeyRef:
              name: omegasite-secrets
              key: database-url
        - name: SECRET_KEY_BASE
          valueFrom:
            secretKeyRef:
              name: omegasite-secrets
              key: secret-key
        livenessProbe:
          exec:
            command:
            - bin/omegasite
            - eval
            - Omegasite.Release.healthcheck()
          initialDelaySeconds: 30
          periodSeconds: 30
```

## SSL/TLS Configuration

### Let's Encrypt (Free)

```elixir
# config/prod.exs or config/runtime.exs
config :omegasite, OmegasiteWeb.Endpoint,
  url: [host: "yourdomain.com", port: 443],
  force_ssl: [hsts: true],
  https: [
    port: 443,
    keyfile: "/path/to/privkey.pem",
    certfile: "/path/to/cert.pem"
  ]
```

### Fly.io SSL (Automatic)

Fly.io automatically provides and renews SSL certificates.

### Self-signed Certificates (Dev)

```bash
# Generate certificate
openssl req -x509 -newkey rsa:4096 -keyout privkey.pem -out cert.pem -days 365 -nodes

# Use in development
https: [
  port: 4001,
  keyfile: "path/to/privkey.pem",
  certfile: "path/to/cert.pem"
]
```

## Monitoring & Logging

### Application Logs

```bash
# View logs in Docker
docker-compose logs -f app

# View logs in Fly.io
flyctl logs

# View logs in Kubernetes
kubectl logs -f deployment/omegasite
```

### Log Aggregation

For production, use a logging service:

```elixir
# config/prod.exs
config :logger,
  level: :info,
  backends: [
    {LoggerFileBackend, [path: "/var/log/omegasite.log"]}
  ]
```

Popular options:
- **Datadog**: APM and log aggregation
- **LogRocket**: Error tracking and user sessions
- **Sentry**: Error tracking
- **New Relic**: Performance monitoring

### Health Monitoring

Monitor the health check endpoint:

```bash
# Check application health
curl http://localhost:4000/health

# Or if running in release
bin/omegasite eval "Omegasite.Release.healthcheck()"
```

## Database Maintenance

### Backups

```bash
# Backup Postgres database
pg_dump postgresql://user:pass@host/db > backup.sql

# Restore
psql postgresql://user:pass@host/db < backup.sql

# Automated backups with Fly.io
flyctl volumes create pg_data --size 10
```

### Migration Safety

Always test migrations in staging before production:

```bash
# Create backup before migration
pg_dump > pre-migration-backup.sql

# Run migration
mix ecto.migrate

# Verify data integrity
# Run tests against production backup
```

## Performance Optimization

### Database Connection Pooling

```elixir
# config/runtime.exs
pool_size = String.to_integer(System.get_env("POOL_SIZE") || "10")

config :omegasite, Omegasite.Repo,
  pool_size: pool_size
```

For production: `POOL_SIZE=20`

### Caching

Implement caching for frequently accessed data:

```elixir
# Cache posts for 1 hour
def get_published_posts() do
  {:ok, result} = ConCache.get_or_store(:posts, fn ->
    Blog.list_published_posts()
  end)
  result
end
```

### Asset Compression

Assets are automatically compressed:

```bash
# Production asset build
mix assets.deploy
```

## Disaster Recovery

### Backup Strategy

1. **Daily automated backups** to cloud storage
2. **Weekly full backups** retained for 4 weeks
3. **Test restoration** quarterly
4. **Document recovery procedures**

### Rollback Plan

```bash
# Rollback to previous Docker image
docker run -d \
  --name omegasite-previous \
  myregistry.com/omegasite:0.0.9

# Or with docker-compose
docker-compose up -d --build  # Reverted Dockerfile
```

## Security Checklist

- [ ] Set strong `SECRET_KEY_BASE`
- [ ] Use SSL/TLS (HTTPS)
- [ ] Enable CORS protections
- [ ] Set secure database password
- [ ] Use environment variables for secrets
- [ ] Implement rate limiting
- [ ] Enable CSRF protection
- [ ] Regular security updates
- [ ] Monitor for vulnerabilities
- [ ] Implement backup/recovery
- [ ] Use health checks
- [ ] Enable logging
- [ ] Review dependency vulnerabilities

```bash
# Check dependencies
mix hex.audit
```

## Troubleshooting

### Application Won't Start

```bash
# Check logs
docker-compose logs app

# Check environment variables
docker-compose exec app env | grep -i secret

# Test database connection
docker-compose exec app bin/omegasite eval "Omegasite.Repo.query!(\"SELECT 1\")"
```

### Database Connection Issues

```bash
# Check database is running
docker-compose ps

# Test connection
docker-compose exec postgres psql -U postgres -c "SELECT 1"

# Check DATABASE_URL
docker-compose exec app echo $DATABASE_URL
```

### High Memory Usage

```bash
# Increase available memory
docker update --memory 2g omegasite_app

# Or in docker-compose
services:
  app:
    deploy:
      resources:
        limits:
          memory: 2G
```

## Next Steps

1. Choose a deployment platform (Fly.io recommended)
2. Set up CI/CD pipeline (GitHub Actions, GitLab CI)
3. Configure monitoring and alerts
4. Establish backup and disaster recovery procedures
5. Document runbooks for common operations
6. Plan capacity and scaling strategy
