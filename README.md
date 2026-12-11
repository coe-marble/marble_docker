# marble_docker

A plain Python package containing Marble Docker build assets.

Install it with:

```bash
python3 -m venv .venv
. .venv/bin/activate
python -m pip install ./src/marble_docker
```

The installed package contains `docker_base/` and `ros_image/`, including
their nested files. Print the absolute path to an installed file with:

```bash
marble-docker-path ros_image/Dockerfile
```

Use the vehicle repository's `docker/<vehicle>/files` directory as the Docker
build context. The Jetski build script locates the image Dockerfile with this
command.

The host development image profile lives in
[`marble_vehicle_dev/docker/host_dev_img`](https://github.com/coe-marble/marble_vehicle_dev/tree/main/docker/host_dev_img).
