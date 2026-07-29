* Linux Dependiencies

```bash
apt-get update && apt-get install -y \
  locales build-essential chrpath diffstat gawk git libtool \
  texinfo unzip wget python3 python3-pip python3-pexpect \
  cpio python3-git python3-jinja2 libegl1-mesa libsdl1.2-dev \
  libgmp-dev libmpfr-dev libmpc-dev build-essential \
  zstd liblz4-tool pylint xterm dfu-util sudo u-boot-tools

locale-gen en_US.UTF-8

```


* Create builder user

```bash
# 1. Create a non-root user with sudo permissions
useradd -m -s /bin/bash builder
echo "builder ALL=(ALL) NOPASSWD:ALL" >> /etc/sudoers

# 2. Grant the builder user ownership of the workspace
chown -R builder:builder /workspace

# 3. Switch to the builder user
su - builder

export LANG=en_US.UTF-8
export LANGUAGE=en_US:en
export LC_ALL=en_US.UTF-8

echo "export LANG=en_US.UTF-8" >> ~/.bashrc
echo "export LANGUAGE=en_US:en" >> ~/.bashrc
echo "export LC_ALL=en_US.UTF-8" >> ~/.bashrc
```









* Fetch the Updated Edison Yocto Layer

```bash
cd /workspace


# 1. Clear out ALL 'insteadOf' rules from your global Git config
git config --global --unset-all url."https://git.yoctoproject.org/r/".insteadOf
git config --global --unset-all url."https://git.yoctoproject.org/".insteadOf

# 2. Add the correct HTTPS rewrite rule cleanly
git config --global url."https://git.yoctoproject.org/".insteadOf git://git.yoctoproject.org/

# 3. Double check your .gitconfig to make sure the /r/ is completely gone
git config --global --list

# Clone the modern meta-intel-edison layer
git clone https://github.com/edison-fw/meta-intel-edison.git


# Create link for build shortcuts
ln -sf meta-intel-edison/utils/Makefile.mk Makefile

# Download required Yocto dependencies & layers
make setup




```bash
cd ..

# 1. Create a native, case-sensitive build directory inside the container
sudo mkdir -p /tmp/edison-build
sudo chown -R builder:builder /tmp/edison-build

# 2. Append the custom TMPDIR path to BitBake's local.conf
echo 'TMPDIR = "/tmp/edison-build"' >> /workspace/out/linux64/build/conf/local.conf

# Limit BitBake Parallelism (Prevents RAM Exhaustion)
# Limit BitBake to 4 parallel threads during heavy GCC compilation
echo 'BB_NUMBER_THREADS = "4"' >> /workspace/out/linux64/build/conf/local.conf
echo 'PARALLEL_MAKE = "-j 4"' >> /workspace/out/linux64/build/conf/local.conf


cd /workspace

# Run the build
make edison-image 
```

* If GCC-failed because it ran out of memory
```bash
# Clean the failed gcc-cross build state
cd /workspace/out/linux64/build
source /workspace/out/linux64/poky/oe-init-build-env /workspace/out/linux64/build
bitbake -c cleansstate gcc-cross-i686

# Resume the main image build from workspace
cd /workspace
make edison-image

```

* If NodeJS failed because it ran out of memory

```bash
# 1. Initialize environment (if opening a new shell terminal)
cd /workspace/out/linux64/build
source /workspace/out/linux64/poky/oe-init-build-env /workspace/out/linux64/build

# 2. Clean the failed nodejs-native task
bitbake -c cleansstate nodejs-native

# 3. Resume the image build from workspace
cd /workspace
make edison-image
```