FROM golang:1.24-alpine AS build
WORKDIR /src
COPY go.mod go.sum ./
RUN go mod download
COPY main.go ./
RUN CGO_ENABLED=0 go build -trimpath -o /users .
FROM scratch
COPY --from=build /users /users
USER 65532:65532
EXPOSE 8080
ENTRYPOINT ["/users"]
