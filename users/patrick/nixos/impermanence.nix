{ config, lib, ... }:
{
  hm.home.persistence = {
    "/state" = {
      files = [
        ".ssh/known_hosts"
        ".claude.json"
        ".claude.json.backup"
      ];
      directories = [
        "repos"
        "Downloads"

        "Zotero"
        ".zotero"

        ".config/ts3client"

        ".config/xournalpp"
        ".cache/xournalpp"

        ".local/state/nix"
        ".local/state/wireplumber"

        ".config/BambuStudio"
        ".config/OrcaSlicer"
        ".local/share/orca-slicer"

        ".cache/typst"

        ".config/streamcontroller"
        ".local/share/streamcontroller"
        #TODO: remove once merged
        ".var/app/com.core447.StreamController/"

        # for netflix
        ".config/google-chrome"
        ".cache/google-chrome"
        # for netflix
        ".config/disneyplus"
        ".config/amazon-prime"

        ".config/gh"

        ".local/share/osu"
        ".config/awakened-poe-trade"
        ".local/share/pobfrontend"

        ".local/share/monado"

        ".config/timewarrior"
        ".local/share/timewarrior"

        ".local/share/keyrings"

        # For nextcloud client install
        "Nextcloud"
        ".config/Nextcloud"
        ".config/dconf"

        # for electron signal app state
        ".config/Signal"
        ".config/streamlink-twitch-gui"
        ".config/discord"
        ".config/WebCord"
        ".local/share/TelegramDesktop"

        ".cache/mpv"
        ".claude"
        ".codex"
        ".pi"
        ".omp"
        ".cache/llama.cpp"

        ".config/Element"
        ".config/bs-manager"
        ".local/share/bs-manager"

        ".config/spotify"
        ".cache/spotify"
        ".local/share/cargo"
        ".local/share/wallpapers"
        ".factorio"

        ".config/obsidian"
        ".config/Zulip"
        ".config/Slack"
        ".local/share/Terraria"
        ".local/share/vicinae"

        ".local/share/password-store"

        ".local/share/calibre-lib"
        ".config/calibre"
        ".cache/calibre"
      ];
    };
    "/panzer/state".directories = lib.lists.optionals (config.disko.devices.zpool ? "panzer") [
      "videos"
    ];
  };
}
