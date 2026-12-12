#!/usr/bin/env bash
# Boots the latest released Pond to try it, in a GitHub Codespace or on any Linux with QEMU: no Podman, no image to
# build. The setup page is at port 8080. It runs until Ctrl-C, which shuts it down, and keeps what you did in out/try/:
# vm/try.sh --fresh starts over. For the Pond you've changed, build it and use vm/shell.sh.
set -euo pipefail

VM="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
readonly OUT="${POND_OUT:-$VM/../out}/try"
readonly RELEASE="https://github.com/mayfly-labs/pond/releases/latest/download"
# The Pond gets every CPU here, and all the memory but 4 GB, between the 4096 MiB it asks for and 12288. A model it
# runs itself has to fit in that.
spare=$(($(awk '/^MemTotal:/ { print $2 }' /proc/meminfo) / 1024 - 4096))
spare=$((spare < 4096 ? 4096 : spare > 12288 ? 12288 : spare))
readonly MEMORY="${POND_MEMORY:-$spare}" CPUS="${POND_CPUS:-$(nproc)}"

die() {
  echo "$*" >&2
  exit 1
}

command -v qemu-system-x86_64 qemu-img >/dev/null || die "This needs QEMU: apt-get install qemu-system-x86 qemu-utils"
mkdir -p "$OUT"
cd "$OUT"
[[ "${1:-}" != --fresh ]] || rm -f disk.qcow2 pond-disk1.vmdk

if [[ ! -e pond-disk1.vmdk ]]; then
  echo "Downloading the latest Pond, about 1.2 GB"
  rm -f disk.qcow2
  # The checksum first, so a network blip after the long download can't waste it.
  fetch=(curl --fail --location --retry 5 --retry-all-errors)
  "${fetch[@]}" --silent --show-error --output pond.ova.sha256 "$RELEASE/pond.ova.sha256"
  "${fetch[@]}" --progress-bar --output pond.ova "$RELEASE/pond.ova"
  sha256sum --check --quiet pond.ova.sha256
  tar --extract --file pond.ova pond-disk1.vmdk
  rm pond.ova pond.ova.sha256
fi
# What the Pond writes goes here, and the release's disk stays as it was.
[[ -e disk.qcow2 ]] || qemu-img create -q -f qcow2 -b pond-disk1.vmdk -F vmdk disk.qcow2

accel=(-accel kvm -cpu host)
if [[ ! -w /dev/kvm ]]; then
  echo "No /dev/kvm: emulating the processor instead, so expect the Pond to take many minutes to start"
  accel=(-accel tcg -cpu max)
fi

# The Pond shows its setup code on its screen, which nobody sees here, so the VM's firmware hands it a unit that says
# it on the serial port too. The image doesn't change, and only a VM's firmware can do this.
unit='[Unit]
Description=Say the setup code on the serial port
After=pond-setup-code.service pond-setup.service

[Service]
Type=oneshot
StandardOutput=tty
TTYPath=/dev/ttyS0
ExecStart=/bin/sh -c "if test -e /var/lib/pond/setup-done; then echo POND-READY; else sed s/^/POND-CODE:/ /var/lib/pond/setup-code; fi"'
wants='[Unit]
Wants=pond-try.service'

: >console.log
rm -f monitor.in monitor.out
mkfifo monitor.in monitor.out
# In a session of its own, so Ctrl-C reaches this script and not QEMU, which would pull the Pond's plug.
setsid qemu-system-x86_64 -machine q35 "${accel[@]}" -smp "$CPUS" -m "$MEMORY" -display none \
  -serial file:console.log -monitor pipe:monitor \
  -drive if=virtio,file=disk.qcow2 \
  -netdev user,id=net,hostfwd=tcp:127.0.0.1:8080-:80 -device virtio-net-pci,netdev=net,romfile= \
  -smbios "type=11,value=io.systemd.credential.binary:systemd.extra-unit.pond-try.service=$(printf '%s\n' "$unit" | base64 --wrap=0)" \
  -smbios "type=11,value=io.systemd.credential.binary:systemd.unit-dropin.multi-user.target~pond-try=$(printf '%s\n' "$wants" | base64 --wrap=0)" &
qemu=$!

# Presses the Pond's power button and waits, so it writes what it holds to its disk first.
shut_down() {
  trap 'kill "$qemu" 2>/dev/null; exit 1' INT TERM HUP
  # The terminal may be gone, which mustn't keep the button from being pressed.
  printf '\nShutting the Pond down. Ctrl-C again pulls the plug.\n' || true
  if kill -0 "$qemu" 2>/dev/null; then echo system_powerdown >monitor.in; fi
  while kill -0 "$qemu" 2>/dev/null; do sleep 1; done
  exit 0
}
trap shut_down INT TERM HUP

echo "Starting the Pond with $CPUS CPUs and $MEMORY MiB. Its console is in $OUT/console.log"
until said="$(grep --text --only-matching --extended-regexp 'POND-(READY|CODE:[0-9A-Z-]+)' console.log | tail --lines 1)" && [[ -n "$said" ]]; do
  kill -0 "$qemu" 2>/dev/null || die "QEMU stopped: see $OUT/console.log"
  sleep 3
done

page="http://localhost:8080/"
if [[ -n "${CODESPACE_NAME:-}" ]]; then
  page="https://$CODESPACE_NAME-8080.$GITHUB_CODESPACES_PORT_FORWARDING_DOMAIN/"
fi
if [[ "$said" == POND-READY ]]; then
  echo "This Pond is already set up: open Mayfly from your phone, over Tailscale."
else
  link="$page#${said#POND-CODE:}"
  printf '\nSet up your Pond:\n\n  %s\n\n' "$link"
  # Only a Codespace's link is one a phone can open.
  if [[ -n "${CODESPACE_NAME:-}" ]] && command -v qrencode >/dev/null; then
    qrencode --type=ansiutf8 --margin=2 "$link"
  fi
fi
echo "Ctrl-C shuts the Pond down."
wait "$qemu"
