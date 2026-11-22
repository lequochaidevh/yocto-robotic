### Repo sync in docker

```sh
docker run --rm -it \
  -e GIT_CONFIG_GLOBAL=/tmp/.gitconfig \
  -v ~/.gitconfig:/tmp/.gitconfig \
  -v ~/yocto-robotic:/manifest \
  -v ~/yocto-robotic/work:/workdir \
  crops/poky:ubuntu-22.04 \
  --workdir=/workdir

# other terminal:
docker ps
docker exec -u 0 <CONTAINER ID> bash -c "apt-get update && apt-get install -y repo"
# docker exec -u 0 <CONTAINER ID> -R pokyuser:pokyuser /home/pokyuser
#

repo init -u /manifest -m scarthgap.xml
repo sync

source sources/poky/oe-init-build-env build
bitbake core-image-minimal
```

#### Note: Add new commit when have any changed in scarthgap.xml
