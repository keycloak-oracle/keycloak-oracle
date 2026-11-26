ARG KC_VERSION=26.8.2
ARG OJDBC_VERSION=23.8.0.25.04
ARG OJDBC_SHA1=4d80d6fb56bbb5e20b3e3fa3183f2af13b533515

# Stage 1: fetch the Oracle JDBC driver with checksum verification
FROM curlimages/curl:8.11.1 AS ojdbc
ARG OJDBC_VERSION
ARG OJDBC_SHA1
RUN curl -fsSL -o /tmp/ojdbc11.jar \
      "https://repo1.maven.org/maven2/com/oracle/database/jdbc/ojdbc11/${OJDBC_VERSION}/ojdbc11-${OJDBC_VERSION}.jar" \
 && echo "${OJDBC_SHA1}  /tmp/ojdbc11.jar" | sha1sum -c -

# Stage 2: official Keycloak image + driver in providers/
# No `kc.sh build` here on purpose: everything stays runtime-configurable,
# and KC 26.8's optimized build does not reliably persist KC_HEALTH_ENABLED.
FROM quay.io/keycloak/keycloak:${KC_VERSION}
ENV KC_DB=oracle
COPY --from=ojdbc /tmp/ojdbc11.jar /opt/keycloak/providers/ojdbc11.jar
