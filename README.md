# South Sudan Climate Service

A climate data API service for South Sudan, built on top of the [Open Geo Service](https://github.com/dhis2/open-geo-service) framework (formerly Open Climate Service). It exposes climate datasets (temperature, precipitation, indices, etc.) via a REST/OpenEO-compatible API for the South Sudan geographic extent.

## Requirements

- Python 3.12+
- [uv](https://docs.astral.sh/uv/) package manager

## Setup

Install dependencies:

```bash
make install
```

Configure the service by editing `climate-service.yaml`:

```yaml
id: south-sudan-climate-service
name: South Sudan Climate Service

extent:
  name: South Sudan
  bbox: [23.15, 3.20, 36.40, 12.70]  # [xmin, ymin, xmax, ymax] WGS84
  country_code: SSD   # ISO 3166-1 alpha-3

data_dir: ./data
```

Create `.env` from the example (it points `GEOSERVICE_CONFIG` at `climate-service.yaml`):

```bash
cp .env.example .env
```

## Running

```bash
make run
```

The API will be available at `http://localhost:8000`. This local install has no web interface; run the Docker image for that.

## Docker

Build and run with Docker:

```bash
docker build -t south-sudan-climate-service .

mkdir -p data

docker run -p 8000:8000 \
  --user "$(id -u):$(id -g)" \
  --env-file .env \
  -v $(pwd)/data:/app/data \
  south-sudan-climate-service
```

`climate-service.yaml` is baked into the image. The image builds on `ghcr.io/dhis2/open-geo-service:main`, so a rebuild with `docker build --pull` picks up upstream changes. Data source keys (`CDS_API_KEY`, `EDH_API_KEY`) come from `.env`; write them without quotes.

The container must be able to write to the data folder, or it stops at startup with `Permission denied: '/app/data/writer.lock'`. `--user` runs it as you, so it can write to your `./data`. Without `--user` it runs as uid 999, which suits a named volume or a folder owned by 999.

A pre-built image is published to the GitHub Container Registry on every push to `main`:

```bash
docker pull ghcr.io/hisptz/south-sudan-climate-service:latest
```

### Upgrading from an image built before the rename

Upstream renamed Open Climate Service to Open Geo Service. When moving an existing deployment:

- **Back up the data folder first.** The first start moves datasets into `catalog/` and state into `state.sqlite3`; going back means restoring the copy.
- **Rename the config variable** if you set it: `CLIMATE_SERVICE_CONFIG` is now `GEOSERVICE_CONFIG`. The image already points it at `/app/climate-service.yaml`.
- **Pass data source keys as environment variables**: `CDS_API_KEY` and `EDH_API_KEY`, for example in `.env`. `~/.ecmwfdatastoresrc` is no longer read. See [Data source credentials](https://open-geo-service.dhis2.org/setup/credentials/).

## Project Structure

```
.
├── climate-service.yaml   # Service configuration (extent, data paths)
├── .env.example           # Points GEOSERVICE_CONFIG at climate-service.yaml
├── data/                  # Local data storage (artifacts, downloads, jobs)
├── Dockerfile
├── Makefile
└── pyproject.toml
```

## CI/CD

GitHub Actions builds and publishes the Docker image to `ghcr.io` on:
- Push to `main` → tagged as `latest`
- Git tags → tagged with the version
- Manual run (`workflow_dispatch`) → rebuild on the latest upstream image

## License

See [open-geo-service](https://github.com/dhis2/open-geo-service) for upstream licensing.
