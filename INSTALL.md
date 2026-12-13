# Install

Run as root (the service has no `User=`, so it runs as root and uses root's `~/.local/bin/uv`).
Install [uv](https://docs.astral.sh/uv/) first if missing: `curl -LsSf https://astral.sh/uv/install.sh | sh`

```
cd /opt
git clone https://github.com/turvas/pytuya2mqtt2 pytuya2mqtt2
cd pytuya2mqtt2
./install.sh
```

`install.sh` installs the requirements with uv, keeping the venv (`.venv`), the Python that uv downloads (`.python`) and uv's cache (`.uv-cache`) inside `/opt/pytuya2mqtt2`, and copies `pytuya2mqtt.service` to `/etc/systemd/system/`.

On a 32-bit Raspberry Pi (armv6l/armv7l) `install.sh` takes the prebuilt packages from [piwheels](https://www.piwheels.org) instead of compiling `cffi` and `cryptography` (they need a C and Rust toolchain, which fails on a Pi). `run.sh` does not install anything at start-up, so re-run `./install.sh` after `git pull`.

Then update `mqtt.ini` (start from `mqtt-sample.ini`) and `devices.json` in `/opt/pytuya2mqtt2` and start the service:

```
systemctl enable --now pytuya2mqtt
journalctl -u pytuya2mqtt -f
```

## Getting devices.json

For each device you need its id, local key, IP address and protocol version. The local key is only available from the Tuya cloud, so you need a free Tuya IoT developer account, with your app (Tuya / Smart Life) linked to it. The README explains why.

1. Get the ids and local keys with the [tinytuya](https://github.com/jasonacox/tinytuya) setup wizard (see its README for creating the Tuya IoT account and API keys):

   ```
   cd /opt/pytuya2mqtt2
   .venv/bin/python -m tinytuya wizard
   ```

   The wizard writes the device list, including the local keys, to `devices.json` in the current directory.

2. Scan your network (the devices must be on the same LAN). The scan reads the keys from the wizard's `devices.json` and adds the IP address and protocol version of each device it finds. Redirect the JSON output to a temporary file first, because redirecting straight into `devices.json` would empty it before the scan can read it, then replace it:

   ```
   .venv/bin/python -m tinytuya scan -json > scan.json
   mv scan.json devices.json
   ```

   The result is a JSON object keyed by IP address, with `name`, `id`, `key`, `ip` and `version` for each device. The program reads this format directly. On Windows, do not redirect with PowerShell's `>`, it writes UTF-16; the program expects UTF-8.

3. Devices behind a Zigbee/BLE gateway have no IP of their own, so the scan does not list them. If you have any, switch to the list format of `devices-sample.json`: keep the gateway's entry and add a `subDevices` list with `name`, `id` and `cid` for each sub-device (the `node_id` in the wizard output).

`devices.json` contains the local keys of your devices. Keep it private and do not commit it.
