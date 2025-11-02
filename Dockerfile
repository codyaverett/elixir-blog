# Build stage
FROM elixir:1.17.3-alpine AS build

WORKDIR /app

# Install build dependencies including Node.js
RUN apk add --no-cache gcc g++ make python3 nodejs npm

# Copy mix files
COPY mix.exs mix.lock ./

# Install hex and rebar
RUN mix local.hex --force && mix local.rebar --force

# Install dependencies
RUN mix deps.get

# Copy source code
COPY . .

# Install Node dependencies for assets
WORKDIR /app/assets
RUN npm install --no-audit --no-fund

WORKDIR /app

# Compile assets (esbuild)
RUN MIX_ENV=prod mix assets.deploy

# Compile the project
RUN MIX_ENV=prod mix compile

# Create a release
RUN MIX_ENV=prod mix release

# Runtime stage
FROM alpine:3.20

# Install runtime dependencies
RUN apk add --no-cache openssl ncurses-libs zlib libstdc++

WORKDIR /app

# Copy the release from the build stage
COPY --from=build /app/_build/prod/rel/omegasite ./

# Create a non-root user
RUN addgroup -g 1000 omegasite && \
    adduser -u 1000 -G omegasite -h /app -s /sbin/nologin omegasite && \
    chown -R omegasite:omegasite /app

USER omegasite

# Expose the default port
EXPOSE 4000

# Health check
HEALTHCHECK --interval=30s --timeout=10s --start-period=5s --retries=3 \
  CMD bin/omegasite eval "Omegasite.Release.healthcheck()" || exit 1

# Run the application
CMD ["bin/omegasite", "start"]
