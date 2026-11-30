#!/bin/bash

# Place real parameters below:
DST_HOST=some.host
DST_PORT=2222
DST_USER=backupX
MNT_POINT=/mnt/sshfs_backupler
REMOTE_CMD=/backup/backupler.sh
CFG="$(hostname -s)"


log() {
    if [ "${LOG_ECHO}" == "1" ]; then
        echo "$1"
    fi
}


sshfs_umount() {
    fusermount -u "${MNT_POINT}" > /dev/null 2>&1
}


trap sshfs_umount EXIT

if [ -n "${DEBUG}" ]; then
    set -x
fi

# Echo messages to the console only when running interactively
if [ -t 1 ]; then
    LOG_ECHO=1
else
    LOG_ECHO=0
fi

REMOTE_CMD_LOCALLY="${MNT_POINT}${REMOTE_CMD}"
REMOTE_CMD_LOCAL_DIR="$(dirname "${REMOTE_CMD_LOCALLY}")"

if [ ! -d "${MNT_POINT}" ]; then
    mkdir -p "${MNT_POINT}"
fi

sshfs_umount

CMD="sshfs -p ${DST_PORT} -o StrictHostKeyChecking=accept-new ${DST_USER}@${DST_HOST}:/ ${MNT_POINT}"
log "Trying to mount remote fs, run: ${CMD}"
${CMD}
CMD_ec="$?"

if [ "${CMD_ec}" -eq 0 ]; then
    log "Success"
else
    log "Mount failed. Exit ${CMD_ec}"
    exit "${CMD_ec}"
fi

cd "${REMOTE_CMD_LOCAL_DIR}" || exit 1

export DST_USER
export DST_HOST
export DST_PORT
export REMOTE_CMD_LOCAL_DIR

"${REMOTE_CMD_LOCALLY}" "${CFG}"
