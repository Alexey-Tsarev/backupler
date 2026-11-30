# Backupler
This is a shell script which makes backup via rsync / ssh.


# Features
 - Use ssh keys for authorization
 - Use Rsync for quick sync data
 - Rsync options per a host (for example max network speed)
 - A current backup is created based on the previous backup by running "cp -al" (hardlinking)
 - Backup all MySQL tables
 - Logging
 - Post process run, e.g. send a message via Email
 - Archive rotation
 - You receive your backuped data as regular files / directories. No zip / tar.gz
 ```
.
├── 2016-09-29_15-02-03
│   ├── etc
│   ├── home
│   ├── opt
│   ├── root
│   ├── srv
│   ├── usr
│   └── var
├── 2016-09-30_15-02-03
│   ├── etc
│   ├── home
│   ├── opt
│   ├── root
│   ├── srv
│   ├── usr
│   └── var
└─── 2016-10-01_15-02-03
    ├── etc
    ├── home
    ├── opt
    ├── root
    ├── srv
    ├── usr
    └── var
```

I use this script to back up VDS hosts
and backup home server to a remote Raspberry Pi 4 host.


# Retention (archive rotation)
`KEEP_LAST_BACKUPS` (default 5) sets how many *previous* snapshots are kept.
The current snapshot is always kept in addition, so a total of
`KEEP_LAST_BACKUPS + 1` snapshots is retained, plus the first snapshot of
each month (controlled by `KEEP_FIRST_BY_UNIQ_STR_PART`, default is 8.

Example: with `KEEP_LAST_BACKUPS=5` a daily backup keeps the 5 most recent
previous snapshots plus today's, plus one snapshot per month.


# MySQL credentials
Use an option file instead of putting the password on the command line
(where it is visible in `ps`):

1. Copy `cfg/example-my.cnf` to the host, set real credentials and restrict permissions:
```sh
chmod 600 /backup/.my.cnf
```
The file must be readable by the user running `backupler.sh`.

2. In the config file set:
```sh
MYSQL_AUTH_OPT="--defaults-extra-file=/backup/.my.cnf"
```
For MySQL inside Docker the path must exist *inside the container*:
```sh
MYSQL_AUTH_OPT="--defaults-extra-file=/root/.my.cnf"
MYSQL_CMD="docker exec -i mysql mysql"
MYSQL_DUMP_CMD="docker exec -i mysql mysqldump"
```

`--defaults-extra-file` must be the first option passed to `mysql`/`mysqldump`;
`backupler.sh` places `MYSQL_AUTH_OPT` immediately after the command.

For backward compatibility the old style still works:
```sh
MYSQL_HOST=127.0.0.1
MYSQL_USER=root
MYSQL_PASS=password
```

# Retries and failures
`RSYNC_RETRIES` (default 5) is the number of rsync attempts per source directory.
`RSYNC_RETRY_SLEEP` seconds (default 60) - the pause for a next attempt.
---


Good Luck and Best Regards,  
Alexey Tsarev, Tsarev.Alexey at gmail.com
