# ---------- Build stage ----------
FROM golang:1.21-alpine AS builder

WORKDIR /app

# Copy entire source (includes vendor/)
COPY . .

# Disable modules explicitly
ENV GO111MODULE=off

# Build catalogue service
WORKDIR /app/cmd/cataloguesvc
RUN CGO_ENABLED=0 GOOS=linux GOARCH=amd64 go build -o catalogue

# ---------- Runtime stage ----------
FROM alpine:3.19

# Create non-root user & group
RUN addgroup -S appgroup && adduser -S appuser -G appgroup

WORKDIR /app

# Copy compiled binary
COPY --from=builder /app/cmd/cataloguesvc/catalogue .

# Change ownership
RUN chown -R appuser:appgroup /app

# Switch to non-root user
USER appuser

# Healthcheck
HEALTHCHECK CMD wget -qO- http://localhost:8080/health || exit 1

# Expose service port
EXPOSE 8080

# Run service
CMD ["./catalogue"]
