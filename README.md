# Keycloak + Oracle JDBC driver (Keycloak 26.x)

Official `quay.io/keycloak/keycloak` image plus the Oracle JDBC driver
(`ojdbc11`) in `providers/`, for running Keycloak 26.x against Oracle
Database / Autonomous Database.

The upstream image ships no Oracle driver; this adds one. Nothing else is
customized — no `kc.sh build`, no baked configuration. All configuration
is runtime (env vars), so run the image with plain `kc.sh start`, which
builds on startup.

## Tags

| tag | meaning |
|---|---|
| `latest` | current pinned versions on `main` |
| `26.8.2` | Keycloak version only |
| `26.8.2-ojdbc23.8.0.25.04` | exact Keycloak + driver pair |

Multi-arch: `linux/amd64`, `linux/arm64`.

A weekly CI rebuild (schedule trigger) re-runs `FROM quay.io/keycloak/keycloak:<ver>`
so base-image rebuilds — including JVM security fixes — propagate automatically.

## Bump a version

Edit the `env:` block in `.github/workflows/docker.yml`:

```yaml
env:
  KC_VERSION: "26.8.2"
  OJDBC_VERSION: "23.8.0.25.04"
  OJDBC_SHA1: "<sha1 of the ojdbc11 jar from Maven Central>"
```

Dockerfile args carry the same defaults for local builds.

## Usage

Runtime config is standard Keycloak (`KC_*` env vars). The pieces that
matter for Oracle:

```
KC_DB=oracle
KC_DB_URL=jdbc:oracle:thin:@(description=...your TNS...)
KC_DB_USERNAME=...
KC_DB_PASSWORD=...
```

Known pitfall (verified on 26.8.2): this image has no build step, so
`start --optimized` refuses to start and exits with code 2 ("The
'--optimized' flag was used for first ever server start ... use
'kc.sh build' to build the server first"). Use plain `kc.sh start`, or
bake build-time options such as `KC_HEALTH_ENABLED` in a derived image:

```dockerfile
FROM ghcr.io/keycloak-oracle/keycloak-oracle:<tag>
ENV KC_HEALTH_ENABLED=true
RUN /opt/keycloak/bin/kc.sh build
```

Also note the management interface serves HTTPS, so Kubernetes probes
against it need `scheme: HTTPS`.

## Local build

```sh
docker buildx build --platform linux/arm64 -t kc-oracle:test .
```
