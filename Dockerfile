FROM golang:1.27.4-alpine AS build
WORKDIR /src
COPY go.mod go.sum ./
RUN go mod download
COPY cmd ./cmd
COPY internal ./internal
RUN CGO_ENABLED=0 go build -mod=readonly -trimpath -buildvcs=false \
    -ldflags="-s -w" -o /out/kinpage-relay ./cmd/kinpage-relay

FROM scratch
ARG RELAY_REVISION=local
LABEL org.opencontainers.image.source="https://github.com/puremixlab/kinpage-relay" \
      org.opencontainers.image.revision="$RELAY_REVISION"
COPY --from=build --chmod=0755 /out/kinpage-relay /kinpage-relay
USER 65532:65532
EXPOSE 8781
ENTRYPOINT ["/kinpage-relay"]
