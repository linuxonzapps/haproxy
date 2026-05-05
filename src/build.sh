#!/bin/bash
set -e -o pipefail
read -ra arr <<< "$@"
version=${arr[1]}
trap 0 1 2 ERR
# Extract DISTRO details for tagging
if [ -f /etc/os-release ]; then
    . /etc/os-release
    DISTRO="$ID-$VERSION_ID"
    if [ "$VERSION_CODENAME" != "" ]; then
        DISTRO="$ID-$VERSION_CODENAME"
    fi
fi
current_dir="$PWD"
echo $DISTRO > .distro_zab.txt
apt-get update && apt-get install sudo -y
# Build static binary
sed -i '/make all/s/$/ LDFLAGS="-static"/' /tmp/linux-on-ibm-z-scripts/HAProxy/${version}/build_haproxy.sh
bash /tmp/linux-on-ibm-z-scripts/HAProxy/${version}/build_haproxy.sh -y
tar cvfz haproxy-${version}-linux-s390x.tar.gz -C /usr/local/sbin haproxy -C /usr/local/sbin haproxy-reload -C /usr/local/sbin haproxy-dump-certs
exit 0
