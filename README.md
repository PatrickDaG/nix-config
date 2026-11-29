# Meine wundervolle nix config  ❄️

[Structure](./STRUCTURE.md)


## Hosts
| | Name | Device | Description
---|---|---|---
💻 | patricknix | HP spectre x360 | Patrick's laptop, mainly used for on the go university
💻 | thinknix | ThinkPad | Work laptop
🖥️ | desktopnix | Intel i5-8600K <br> NVIDIA GeForce GTX 1080 <br> 32 GiB RAM | Patrick's desktop, used for most development and gaming
🖥️ | elisabeth | AMD Ryzen 7 5800X <br> 32 GiB RAM | Server running most cloud services
🖥️ | nucnix | Intel NUC | Gateway for internal home network
🖥️ | mailnix | Hetzner VPS | Static IP server running mail
🖥️ | torweg | Hetzner VPS | Static IP server running gateway services

## User Configuration
This showcases my end user setup, which I dailydrive on all my hosts.

| | Programm | Description
---|---|---
🐚 Shell | [ZSH](./users/patrick/programs/zsh/default.nix) & [Starship](./users/patrick/programs/zsh/starfish.nix) | ZSH with FZF autocomplete, starship prompt, sqlite history and histdb-skim for fancy reverse search
🪟 WM | [Niri](./users/patrick/wayland/niri.nix) | Scrolling tiling window manager
🖼️ Styling | [Stylix](./users/patrick/theme.nix) | globally consistent styling
📝 Editor | [NeoVim](./users/patrick/programs/nvim/default.nix) | Extensively configured neovim
🎮 Gaming | [Bottles](./users/patrick/programs/bottles.nix) & [Steam](./users/patrick/programs/steam.nix) | Pew, Pew and such
🌐 Browser | [Firefox](./users/patrick/programs/firefox.nix) | Heavily configured Firefox to still my privacy and security needs
💻 Terminal | [Kitty](./users/patrick/programs/kitty.nix) | fast terminal
🎵 Music | [Spotify](./users/patrick/programs/spicetify.nix) | Fancy looking spotify using spicetify
📫 Mail | [Thunderbird](./users/patrick/programs/thunderbird.nix) | Best email client there is

## Service Configuration
These are services I've set up

| | Programm | Description
---|---|---
💸 Budgeting | [FireflyIII](./config/services/firefly.nix) | Self Hosted budgeting tool
🛡️ AdBlock | [AdGuard Home](./config/services/adguardhome.nix) | DNS Adblocker
📝 Blog | [Blog](./config/services/blog.nix) | Personal blog
🔨 Git | [Forgejo](./config/services/forgejo.nix) | Selfhosted GitHub alternative
📊 Monitoring | [Grafana](./config/services/grafana.nix) | Monitoring dashboards
🏠 Home | [Home Assistant](./config/services/homeassistant.nix) | Home automation
📸 Photos | [Immich](./config/services/immich.nix) | Selfhosted Google Photos equivalent
▶️ Video | [Invidious](./config/services/invidious.nix) | Privacy-friendly YouTube frontend
🎬 Media | [Jellyfin](./config/services/jellyfin.nix) | Media server
🔒 SSO | [Kanidm](./config/services/kanidm.nix) | Secure single sign on Identity Provider
🔗 Bookmarks | [Linkwarden](./config/services/linkwarden.nix) | Bookmark manager
🍽️ Recipes | [Mealie](./config/services/mealie.nix) | Recipe manager
📧 E-Mail | [Stalwart](./config/services/stalwart.nix) | All in one mail server
🌧️ Cloud | [NextCloud](./config/services/nextcloud.nix) | All in one cloud solution providing online File storage as well as notes, contacts and calendar synchronization
🗄️ Documents | [Paperless](./config/services/paperless.nix) | Machine learning supported document organizing platform
📁 NAS | [Samba](./config/services/samba.nix) | Local network shared storage
📰 Feedreader | [freshRSS](./config/services/freshrss.nix) | Hosted RSS feed aggregator
🔑 Passwords | [Vaultwarden](./config/services/vaultwarden.nix) | Self hosted bitwarden server
🎵 Music | [Your Spotify](./config/services/yourspotify.nix) | Spotify listening habits analyzer


## External dependencies
These are notable external flakes which this config depend upon

| Name | Usage |
---|---
[NixVim](https://github.com/nix-community/nixvim) | NeoVim using nix
[MicroVM](https://github.com/astro/microvm.nix) | Declarative VMs
[Disko](https://github.com/nix-community/disko)| disk partitioning
[nixos-generators](https://github.com/nix-community/nixos-generators) | generate installers
[home-manager](https://github.com/nix-community/home-manager) | user config
[agenix](https://github.com/ryantm/agenix) | secret files for nix
[agenix-rekey](https://github.com/oddlama/agenix-rekey) | secret files that are git commitable
[nixos-nftables-firewall](https://github.com/thelegy/nixos-nftables-firewall) | nftables based firewall
[impermanence](https://github.com/nix-community/impermanence) | stateless filesystem
[lanzaboote](https://github.com/nix-community/lanzaboote) | Secure Boot
[stylix](https://github.com/danth/stylix) | theming
[spicetify](https://github.com/Gerg-l/spicetify-nix) | spotify looking fancy



## How-To

### Update local packages

From the repository root, use `update-packages` to update all local targets for your system:

```bash
update-packages
```

This runs `nix-update --flake` with default options for each package, one at a time.
It attempts every target, lists all failures at the end, and exits nonzero if any failed.
Run packages that need extra options individually. For example:

```bash
nix-update --flake habitica --subpackage client
```

### Add additional hosts

2. Create host configuration in `hosts/<name>`
    1. Create and fill `default.nix`
    1. Fill `net.nix`
    1. Fill `fs.nix`
    2. Don't forget to add necessary config for filesystems, etc.
3. Generate ISO image using `nix build --print-out-paths --no-link .#images.<target-system>.live-iso`
    - This might take multiple minutes(~10)
    - Alternatively boot an official nixos image connect with password
3. Copy ISO to usb using dd
3. After booting copy the installer to the live system using `nix copy --to <target> .#minimalConfigurations.<target-system>.config.system.build.installFromLive`
4. Run the installer script from the nix store of the live system
    - you can get the path using `nix path-info .#minimalConfigurations.<target-system>.config.system.build.installFromLive`
4. Export all zpools and reboot into system
6. Retrieve hostkeys using `ssh-keyscan <host> | grep -o 'ssh-ed25519.*' > host/<target>/secrets/host.pub`
5. Deploy system

### Add new services
1. Add service config to `config/services/<service>`
    1. Add Impermanence
    1. Add allowed ports
1. Add id to `ids.json`
2. Add UID to `config/basic/users.nix`
2. Add definitions to `globals.nix`
2. Add Container/VM to `hosts/<host>/guests.nix`
3. Run `agenix generate && agenix rekey`
4. Deploy system
5. Fetch ssh hostkey using `ssh-keyscan`
5. Rekey again `agenix rekey`
6. Deploy again

### Deploy standalone on non-nixos config
1. Install nix
2. Add patrick user
3. Add patrick to trusted users
4. Add `nix-experimental-features = nix-command flakes` to the `nix.conf`
4. `nix copy --to <remote> .#homeConfigurations.patrick.activationPackages`
5. Run `<out>/activate` on remote host
6. run `kitten ssh <remote>` once to coype terminfo files

### Add secureboot to new systems

1. generate keys with `sbctl create-keys`
1. tar the resulting folder using `tar cvf secureboot.tar -C /var/lib/sbctl .`
1. Copy the tar to local using scp and encrypt it using rage
    - `rage -e -R ./secrets/recipients.txt secureboot.tar -o <host>/secrets/secureboot.tar.age`
1. safe the encrypted archive to `hosts/<host>/secrets/secureboot.tar.age`
1. *DO NOT* forget to delete the unecrypted archives
1. Deploy your system with lanzaboote enabled
1. ensure the boot files are signed using `sbctl verify`
1. Now reboot the computer into BIOS and enable secureboot,
    this may include removing any existing keys
1. bootctl should now read `Secure Boot: disabled (setup)`
1. you can now enroll your secureboot keys using
1. `sbctl enroll-keys`
    If you want to be able to boot microsoft signed images append `--microsoft`
1. Time to reboot and pray

### Add TPM unlock

1. Run `systemd-cryptenroll --tpm2-with-pin=<yes/no> --tpm2-device=auto /dev/<...>`

### Reenroll TPM keys

1. list keyslots`systemd-cryptenroll /dev/disk`
1. delete keyslot `# systemd-cryptenroll /dev/disk --wipe-slot=tpm2`

> [!warning] Keep your password slot
> If you delete your password slot you can no longer change the superblock, e.g. enroll new keys, add a new password. don't do it

> [!note] Wipe slot argument
> you can set the slot to `tpm2` to ensure you keep your password
- redeploy tpm key `systemd-cryptenroll --tpm2-with-pin={yes/no} --tpm2-device=auto <device>``

### Deploy from new host

If deploying from a host not containing the necessary nix configuration option append
```bash
--nix-option allow-unsafe-native-code-during-evaluation true
```
