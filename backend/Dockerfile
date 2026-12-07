FROM golang:1.24-alpine AS builder
WORKDIR /app
RUN apk add --no-cache git ca-certificates tzdata
COPY go.mod go.sum* ./
RUN go mod download
COPY . .
RUN CGO_ENABLED=0 GOOS=linux go build -o /app/server ./cmd/server && \
    CGO_ENABLED=0 GOOS=linux go build -o /app/migrate ./cmd/migrate && \
    CGO_ENABLED=0 GOOS=linux go build -o /app/migrate-legacy ./cmd/migrate-legacy

FROM alpine:3.21
WORKDIR /app
RUN apk add --no-cache ca-certificates tzdata
COPY --from=builder /app/server /app/server
COPY --from=builder /app/migrate /app/migrate
COPY --from=builder /app/migrate-legacy /app/migrate-legacy
COPY migrations ./migrations
EXPOSE 8080
CMD ["/app/server"]
