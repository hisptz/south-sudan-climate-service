# The official Open Geo Service image (formerly Open Climate Service), built from upstream `main`.
# It carries the web interface and the openEO editor, which a git or PyPI install lacks.
FROM ghcr.io/dhis2/open-geo-service:main

# Keep the port and config path earlier versions of this image used, so deployments keep working.
ENV PORT=8000
ENV GEOSERVICE_CONFIG=/app/climate-service.yaml

# Lets the container start under any user (`docker run --user`), which has no home folder to cache in.
ENV NUMBA_CACHE_DIR=/tmp/numba

# Instance config, baked into the image.
COPY climate-service.yaml /app/climate-service.yaml

# Datasets and state: always mount this at runtime.
VOLUME ["/app/data"]

EXPOSE 8000
