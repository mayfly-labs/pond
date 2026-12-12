<div align="center">

<h1>
<img src="assets/logo-animated.svg" alt="" width="260"><br>
Pond
</h1>

<p><em>Because every little app needs a <s>pond</s> home.</em></p>

<p>
<img alt="Status: early" src="https://img.shields.io/badge/status-early-FF9A52?style=flat-square">
<a href="https://docs.fedoraproject.org/en-US/bootc/"><img alt="Fedora bootc 45" src="https://img.shields.io/badge/Fedora%20bootc-45-51A2DA?style=flat-square&logo=fedora&logoColor=white"></a>
<a href="https://podman.io"><img alt="Runs on Podman, rootless" src="https://img.shields.io/badge/runs%20on-Podman%2C%20rootless-892CA0?style=flat-square&logo=podman&logoColor=white"></a>
<a href="https://tailscale.com"><img alt="Network: Tailscale" src="https://img.shields.io/badge/network-Tailscale-242424?style=flat-square&logo=tailscale&logoColor=white"></a>
</p>

<p>
<a href="https://www.openpolicyagent.org/"><img alt="Held to policy: OPA" src="https://img.shields.io/badge/held%20to%20policy-OPA-7D9199?style=flat-square&logo=openpolicyagent&logoColor=white"></a>
<img alt="SELinux: enforcing" src="https://img.shields.io/badge/SELinux-enforcing-2A1E3F?style=flat-square">
<img alt="Architectures: x86_64 and aarch64" src="https://img.shields.io/badge/arch-x86__64%20%C2%B7%20aarch64-2A1E3F?style=flat-square">
</p>

<p>
<a href="https://en.wikipedia.org/wiki/Mayfly"><img alt="Habitat: fresh water" src="https://img.shields.io/badge/habitat-fresh%20water-2A1E3F?style=flat-square"></a>
<img alt="Nymph stage: months to years" src="https://img.shields.io/badge/nymph%20stage-months%20to%20years-E2475E?style=flat-square">
<img alt="Screen: optional" src="https://img.shields.io/badge/screen-optional-2A1E3F?style=flat-square">
<img alt="Shell: yours, off until you ask" src="https://img.shields.io/badge/shell-yours%2C%20off%20until%20asked-E2475E?style=flat-square">
</p>

</div>

Pond runs [Mayfly](https://github.com/JGalego/mayfly) on a spare computer that stays on at home, so a maker's apps keep answering after their laptop is shut.

The operating system's image builds for x86_64 and aarch64, with Mayfly in it, and the x86_64 one boots in a VM, as an appliance for VirtualBox and VMware, and from a USB installer onto a virtual PC's disk. Its setup page takes the owner from the code on the box's screen to their tailnet and their phone. [The design](docs/design.md) says what a Pond is, what is verified and what is still assumed.

| Folder | What is in it |
|---|---|
| [`os/`](os) | The Pond's operating system: Fedora bootc with rootless Podman, Tailscale, a firewall and a health check |
| [`policy/`](policy) | What the build may do and what the image may be, as OPA policies with their own tests |
| [`vm/`](vm) | Makes a disk from the image and boots it on a home network of its own, to prove what it does |
| [`docs/`](docs) | The design |

## Use it

You need a [Tailscale](https://tailscale.com) account with its app on your phone, and a computer that stays on at home, running VirtualBox or VMware, on Wi-Fi or Ethernet. The Pond asks for 2 CPUs, 4 GB of memory and a disk that grows to 64 GB as it fills.

1. Download `pond.ova` from the [latest release](https://github.com/mayfly-labs/pond/releases/latest), and import it.
2. Set its network adapter to **Bridged**, to the Wi-Fi or Ethernet your computer uses, so phones on the home network find `pond.local`, and start it.
3. Scan the QR code on its screen with a phone on the same network, or open the address beside it, and follow the page: it joins the Pond to your tailnet, asks you to turn on HTTPS and turn off key expiry for the Pond in Tailscale's admin console, and pairs your phone with Mayfly. On Android, pause Tailscale until the Pond has joined.

When the page says the Pond is ready, nothing on it listens on your home network any more, and the screen shows where Mayfly is on your tailnet and how the Pond is doing.

### Or on a PC of its own

A used mini PC or thin client with an x86 processor makes a good Pond. **This is new: it has been tried in a virtual machine only, never yet on a real computer.** You need 4 GB of memory or more, a disk of 32 GB or more in the PC, Ethernet, a USB stick of 16 GB or more, and a screen and keyboard for the install. Releases from 0.1.7 carry the installer.

1. Download `pond-installer.img.xz` from the [latest release](https://github.com/mayfly-labs/pond/releases/latest), and write it to the stick with [Raspberry Pi Imager](https://www.raspberrypi.com/software/) or [balenaEtcher](https://etcher.balena.io/), on Windows, macOS or Linux.
2. Start the PC from the stick, in UEFI mode. Secure Boot is untested.
3. Type the number of the disk to install onto, then `delete`. **Everything on that disk is erased.** Only disks inside the PC are listed, never a USB drive. The install needs no network.
4. When it says the Pond is installed, take the stick out and press Enter. The screen shows the QR code: set the Pond up as above.

### Looking after it

**A shell, if you want to look inside.** A Pond is yours, so you can open a shell on it. It is off until you ask, and while it is off nothing listens. In Mayfly's Settings, under General, paste the public key of an SSH key from your computer, one a line, into Shell and turn it on. Then, from a computer on your tailnet, run `ssh root@` and the Pond's name for the whole Pond, or `ssh mayfly@` for your apps: that account runs them, so `podman ps` and `podman logs` work there without root. It takes keys only, no password, and listens on your tailnet and nowhere else. Settings shows the fingerprint of each key it takes, so you can see one you didn't give. Turn it off when you are done. The same page shows how the Pond is doing, and has Update now, Restart and Shut down.

**Backups.** In Mayfly's Settings, under General, give the address of S3-compatible storage, such as Backblaze B2, Cloudflare R2 or a NAS, a bucket, its two keys, and a password of your own. The Pond backs up at once, making the bucket if it isn't there and the keys allow it, then every night at about 2:00, an hour before it updates: Mayfly's state and settings, the keys you saved in it, the files you attached, and each app's records. Everything is encrypted with your password, and without it nobody can read the backups: keep it with your recovery code. The screen and the Pond's page in Settings say how the last one went. To restore onto a new Pond, from 0.1.7: set it up, and before making an app there, give the same storage and password in its Settings and choose **Restore from it**. The apps, their records, the people, the files, the keys and the settings come back; the new Pond keeps its own paired devices and recovery code. Remove the old Pond from Machines in Tailscale first, so the new one takes its name. `restic` on any computer reads the backups too.

**Alerts**, from 0.1.8. In Mayfly's Settings, under General, turn Alerts on, on each phone or computer that should hear from the Pond. None are sent until you do. A device then gets a notification when the Pond is signed out of Tailscale or its key expires within two weeks, when a backup fails or none has ended for two days, when the disk is nearly full, when a boot fails its health check, or when an app stops: once it has lasted five minutes, and only once. They travel through the browser's own push service, Apple's, Google's, Mozilla's or Microsoft's, encrypted so only your device can read them. A Pond that is off, or can't reach the internet, sends nothing. **No alert has reached a real phone yet.**

An iPhone or iPad shows them only for Mayfly added to the Home Screen, which pairs on its own: in Safari, open Settings, Pair a device, Send the link, and copy it, then open Mayfly from the Home Screen and paste it.

**A model on the box**, from 0.1.9. In Mayfly's Settings, under Models, add one, choose Hugging Face and set Runs to On this Pond. Name a repository on Hugging Face that has GGUF files, and pick a file that fits: on a Pond with 4 GB, one of about 1 GB at most, which none of the repositories Mayfly suggests has. The Pond downloads it and runs it itself, so requests and code stay there. It runs on the processor, so expect it to be slow, and a small model may write no app that passes its trial. **It has run in a virtual machine only, and nobody has yet had it make an app.**

**Updates.** A Pond follows the release channel `stable`. It looks for a new image three times a day, and switches to it at 03:00 in the time zone your phone was in when you set the Pond up (UTC if it never said): the screen says when. Once an update has been downloaded, a power cut before then doesn't switch it. If the new image fails its health check three times, the Pond goes back to the one before, writes down the one that failed, and doesn't switch to it again.

**If something looks wrong:**

| What you see | What to do |
|---|---|
| The screen says it waits for the home network | Its network cable is out, or the adapter isn't Bridged. In VirtualBox, apply the network settings again, and pick the adapter your computer is online with |
| `pond.local` doesn't open | Use the address on the screen instead. Some networks and VPNs don't pass `.local` names |
| The setup page says your Pond isn't answering after your phone paired | Setup is over: the Pond closes the page itself. Open Mayfly from your phone |
| Tailscale's key expiry was left on, or the Pond was removed from your tailnet | The screen says the Pond is signed out of Tailscale, and two minutes later its page opens again on your home network: scan the code on the screen, type the recovery code Mayfly showed you once after your phone paired, and sign in to Tailscale again. Your apps and their data stay, and so do your paired devices. If the old Pond is still in Machines in Tailscale's admin console, remove it first. Better: turn key expiry off for the Pond in Machines before it comes to that |
| The Updates line on the screen has an amber `!` | It couldn't look for an update, or one waits for the night. It tries again by itself |
| The Tailscale line says the key expires | Turn off key expiry for the Pond in Machines, in Tailscale's admin console |
| The Backups line says none yet, none since a date, or that the last one failed | Set backups up, or see why in Mayfly's Settings, under General. A Pond that was off at night backs up the next night |

A Pond installed from 0.1.0, 0.1.1 or 0.1.2 can't update itself: bootc refuses to update from a system whose container policy accepts everything by default, as theirs did. Import the next release instead.

## Try it in a Codespace

No computer to spare? [Open a Codespace](https://codespaces.new/mayfly-labs/pond) on this repository, and in its terminal run:

```sh
vm/try.sh
```

It boots the latest release and prints a link to its setup page, with a QR code to scan. You need the same Tailscale account and phone app as above, and you open the link on the phone, signed in to GitHub. The Pond gets the Codespace's CPUs and all its memory but 4 GB, and never less than 4 GB: pick a 4-core Codespace to run a model on it. It keeps what you did until `vm/try.sh --fresh`, and stops with the Codespace: press Ctrl-C first, which shuts it down properly. Without `/dev/kvm` the processor is emulated, and everything is far slower.

## Build it and check it

It needs Podman 5 or later with `overlay` storage, Node 24, [pixi](https://pixi.sh), pre-commit and the [gh](https://cli.github.com) CLI signed in, which checks the attestation of the Mayfly image the Pond pins. The VM needs `/dev/kvm`. Nothing needs root. CI runs all of it on every push, on the newest base Fedora has published, and again at night when the published image lacks a critical or important update Fedora has.

```sh
nvm use && npm ci
pre-commit install
pixi run check-image   # builds localhost/pond and holds it to the policies
vm/disk.sh             # makes out/pond.qcow2 from it
vm/check.sh            # boots it, and checks it from inside and from its network
vm/shell.sh            # boots it with a root shell on its console, to look around
vm/disk.sh --appliance && vm/appliance.sh   # makes out/pond.ova, and boots it as VirtualBox would
vm/disk.sh --installer && vm/installer.sh   # makes out/pond-installer.img.xz, installs from it onto a virtual PC's disk, and boots that
```

## Release it

Every push to `main` that passes CI publishes its image, signed, as `ghcr.io/mayfly-labs/pond:beta`. To release one, tag its commit:

```sh
git tag v0.1.0 <commit> && git push origin v0.1.0
```

The [release workflow](.github/workflows/release.yml) checks the commit's image carries the owner's signature, then ships that same image as `0.1.0` and as `stable`, which every Pond updates from, and attaches `pond.ova` and `pond-installer.img.xz` to the release: the appliance and the installer CI made and tried from that very image, or ones it makes and tries itself when CI no longer has them.

## What is checked

The image is safe only if it does what the design says and nothing else. So the checks pin what it is, not only what it must avoid: a new base image or package that turns a unit on, adds a setuid file or brings another package along fails until someone has read the change and written it into the policy.

| What | How |
|---|---|
| Containerfile: Fedora bootc pinned by digest, for building by hand. CI builds on the newest and labels the image with its digest. Only `FROM`, `RUN`, `COPY`, `ARG` and `LABEL`. A `RUN` starts only `dnf`, `systemctl`, `sed`, `rm` and `bootc`, joined by `&&` alone. Packages by name, from Fedora's repositories, without weak dependencies. Nothing copied but `rootfs/`. The build ends with `bootc container lint --fatal-warnings` | [OPA](https://www.openpolicyagent.org/) via [conftest](https://www.conftest.dev/): [`containerfile.rego`](policy/containerfile.rego). [hadolint](https://github.com/hadolint/hadolint) in pre-commit |
| Image, exactly: the packages it adds to its base and takes from it, the units that start, whether the build or a package turned them on, the masked units, setuid and setgid files, files with capabilities | [`image.rego`](policy/image.rego), on the facts [`image-facts.ts`](policy/image-facts.ts) collects |
| Image, never: another way in than the page and the owner's shell, an SSH server turned on, `authorized_keys`, npm, pip, compilers, Docker, Kubernetes, sudo rules, kernel arguments, an unlocked account, a second root, files anyone can write, secrets in the environment | the same |
| Image, always: SELinux enforcing, and the firewall's default zone `pond`, which lets in `dhcpv6-client` alone | the same |
| In a VM: the health check passes, and a pod is back after a reboot. Before setup, `pond.local` serves the setup page, which takes the right code and no other and offers Tailscale's sign-in, and only TCP 80 answers. Once setup is done nothing answers and `pond.local` no longer resolves, at once and after a reboot | [`vm/check.sh`](vm/check.sh), which scans every TCP port and the usual UDP ports from the Pond's network, over IPv4 and IPv6 |
| As an appliance: it boots from a SATA disk with an Intel network card under BIOS, as VirtualBox runs it. With its network cable out, its screen says it waits for the home network and shows no code. With the cable in, it answers as `pond.local`, and its screen draws itself again with the setup address, its address on the home network, and a QR code that opens the setup page with a code it takes | [`vm/appliance.sh`](vm/appliance.sh), which keeps pictures of the screen, reads their words with `tesseract` and the QR code with `zbarimg`. `vm/check.sh` finds the address on the screen is the box's |
| The USB installer: in a VM with a PC's UEFI firmware, an NVMe disk inside, a USB drive left plugged in and no network, it offers the disk inside alone, writes nothing when another word than `delete` is typed, installs once it is, and leaves the USB drive as it was. With the stick out, the installed Pond boots from the disk and is set up from the QR code on its screen | [`vm/installer.sh`](vm/installer.sh), which types at the VM's keyboard and reads its screen. [`image.rego`](policy/image.rego) keeps the installer to the stick's own boot, and pins the containers policy of its copy of its own image |
| Updates: the box takes its image only when the owner's key signed it, and nothing else from any registry. In a VM it downloads the signed image its channel names, as its timer does, and finds an image from another registry refused | the image's container policy, which refuses by default and takes the Pond's image only signed, enforced at install, and held to it by `image.rego`; [`vm/pond-check.sh`](vm/pond-check.sh). CI checks each signature with `cosign` |
| A Pond updates: it switches to a good image and stays, switches to one that fails its health check and rolls back, writes down the image that failed and skips it when it is staged again. Its time zone is its owner's phone's, and the update timer goes off at 03:00 there. A Pond signed out of Tailscale opens its page for the recovery code, takes no setup code and no wrong code, and closes it again | [`vm/update-check.sh`](vm/update-check.sh) boots it through two images built from the one under test, and [`vm/check.sh`](vm/check.sh) does the zone and the recovery page |
| A model on the box: with 4 GB, Mayfly downloads a small model from Hugging Face and has it write, as the owner's device asks. Its server runs without root, read-only, within a memory limit, on loopback alone, and refuses a wrong key | [`vm/pond-check.sh`](vm/pond-check.sh), with [`vm/model-check.mts`](vm/model-check.mts) as the device and a stand-in for Tailscale |
| The owner's shell: off until a key is given, then a shell for that key alone, as root or as mayfly, no password, only port 22 and only until it is turned off. Signed in as mayfly, Podman sees the apps, and nothing of root's can be read. The root helper Mayfly asks takes three files and refuses a key with options, a private key and a link | [`vm/pond-check.sh`](vm/pond-check.sh) asks as Mayfly would, and [`vm/check.sh`](vm/check.sh) looks from the home network and logs in. The settings are pinned by [`image.rego`](policy/image.rego). A VM has no tailnet, so it can't show that the shell listens on the tailnet's addresses |
| A backup: Mayfly, as pinned, backs the Pond up to S3-compatible storage when the night's timer unit asks, and what it kept restores, without the keys that unlock it. The screen says how the last one went, from what Mayfly wrote, and follows no link in that file's place | [`vm/pond-check.sh`](vm/pond-check.sh), with an S3 server run in the VM, and [`vm/check.sh`](vm/check.sh), which keeps a picture of the screen once set up |
| No important or critical security update is pending | `dnf check-upgrade --security`, in the image, and each night in the published one |
| The Mayfly it pins was built by Mayfly's own CI, and the Pond's Podman is the one it was tested on | `check-image` verifies the image's attestation with `gh attestation verify`, then reads the Podman from Mayfly's CI, at the commit the image was built from |
| The policies do what they say | `opa test` |
| The setup page, the screen, the recovery page and the update guard do what they say | `npm test`, which runs the setup page's server on a port of its own |
| Shell scripts, TypeScript, commit messages | shellcheck, `tsc` with `strict`, Conventional Commits, no assistant trailers |

Not yet: nothing has booted on a Pi, and the aarch64 image is built and held to policy but has never booted. The build isn't reproducible, since its packages are the day's Fedora. The USB installer has run in a VM only: no physical PC, and nothing with Secure Boot on. The owner has imported the appliance into VirtualBox on Windows and set it up, and nobody has into VMware. CI proves a Pond switches to an image and rolls back from a failing one, but not the 03:00 timer's own switch, and not that a recovered Pond joins a tailnet again, since CI has none: the recovery page is proven up to the code. Nobody has restored a real Pond's backup with the button yet: Mayfly's CI restores an app and its records on Podman from a saved state, and tries restic's part with a stand-in. No test has run on a real Pi, or a real phone.

## License

Copyright © 2026 João Galego.

The Pond is licensed under the [GNU Affero General Public License v3.0 only](LICENSE), as Mayfly is.
