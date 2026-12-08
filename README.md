# Weblab 4: Monitoring Apache (`apolo.olimpo.test`)

* `dns` (`ns1.olimpo.test` — `192.168.57.10`): DNS server.
* `web` (`mercurio.olimpo.test` — `192.168.57.11`): web server hosting `apolo.olimpo.test` and `atenea.olimpo.test`.

This lab enables Apache's real-time status endpoint, inspects traffic and resource metrics, and analyzes access and error logs.

## Setup & Project Layout

```bash
vagrant up
vagrant ssh web
```

All commands below run inside the `web` VM.

* `Vagrantfile` / `dns-provision.sh` / `apache2-provision.sh`: VM definitions and provisioning scripts.
* `files/mercurio.olimpo.test/apolo.olimpo.test.conf`: port 80 virtual host updated with the `/server-status` block.
* `files/` & `tests/`: web assets and Hurl test suites.
* `img/`: README screenshots.

## 1. Enabling `/server-status`

```apache
<Location "/server-status">
    SetHandler server-status
    Require local
</Location>
```

Add the status handler inside the port 80 `VirtualHost` in `files/mercurio.olimpo.test/apolo.olimpo.test.conf` (`Require local` restricts access to localhost; use `Require ip 192.168.57.0/24` for the lab subnet).

```bash
sudo a2enmod status
sudo cp /vagrant/files/mercurio.olimpo.test/apolo.olimpo.test.conf /etc/apache2/sites-available/
grep -A3 server-status /etc/apache2/sites-available/apolo.olimpo.test.conf
sudo apache2ctl configtest
sudo systemctl restart apache2
```

Enables the `status` module, deploys the updated virtual host configuration, validates syntax, and restarts Apache.

![The block in the configuration](img/1.png)

```bash
sudo apt install -y curl
curl -L -k http://apolo.olimpo.test/server-status?auto
```

Installs `curl` and queries the status endpoint. Because `weblab-3` redirects HTTP to HTTPS with a `302`, `-L` follows the redirect and `-k` accepts the self-signed certificate to return worker stats (`BusyWorkers`, `IdleWorkers`, `Scoreboard`).

![Status page](img/2.png)

## 2. Key Server Metrics

### HTTP Status Codes

```bash
sudo awk '{print $9}' /var/log/apache2/apolo.olimpo.test.access.log | sort | uniq -c | sort -nr | head -10
```

Counts the most frequent response codes in `access.log` (`sudo` is required because `vagrant` lacks read permissions on `/var/log/apache2/`).

![Status codes](img/3.png)

### Active Connections (Port 80)

```bash
ss -tan state established '( sport = :80 or dport = :80 )' | tail -n +2 | wc -l
```

Displays the number of established TCP connections on port 80.

![Active connections](img/4.png)

### CPU & Memory Usage

```bash
top -u www-data
```

Monitors resource consumption for Apache's `www-data` processes (`q` to exit).

![top for www-data](img/5.png)

## 3. Log Inspection

### Live Log Monitoring

```bash
sudo tail -f /var/log/apache2/apolo.olimpo.test.access.log
```

Streams incoming HTTP requests in real time (`Ctrl + C` to stop).

![tail of access.log](img/6.png)

### Searching for `5xx` Errors & Bots

```bash
sudo grep " 5[0-9][0-9] " /var/log/apache2/apolo.olimpo.test.access.log
```

Filters lines matching a three-digit `5xx` number; in this log, the two matches correspond to the `564`-byte response size of the `302` redirects rather than actual `5xx` server errors.

![grep 5xx](img/7.png)

```bash
sudo tail -n 20 /var/log/apache2/apolo.olimpo.test.error.log
sudo grep -i "bot" /var/log/apache2/apolo.olimpo.test.access.log
```

Checks `error.log` for server issues and searches `access.log` for bot user agents.

![grep bot and tail of error.log](img/8.png)

## 4. Real-Time Traffic with `apachetop`

```bash
sudo apt install -y apachetop
sudo apachetop -f /var/log/apache2/apolo.olimpo.test.access.log
```

Displays live request rates and hit counts as new traffic arrives (`q` to quit).

![apachetop](img/9.png)