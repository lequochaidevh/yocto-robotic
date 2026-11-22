### Repo sync in docker

```sh
docker run --rm -it \
  -v ~/.gitconfig:/home/pokyuser/.gitconfig:ro \
  -v ~/yocto-robotic:/manifest \
  -v ~/yocto-robotic/workspace:/workdir \
  crops/poky:ubuntu-22.04 \
  --workdir=/workdir


# other terminal:
docker ps
docker exec -u 0 <CONTAINER ID> bash -c "apt-get update && apt-get install -y repo"
#

repo init -u /manifest -m scarthgap.xml
repo sync

source sources/poky/oe-init-build-env build
bitbake core-image-minimal
```

#### Note: commit with any changed with scarthgap.xml