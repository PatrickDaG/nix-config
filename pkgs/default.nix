_inputs: [
  (import ./scripts)
  (import ./home-assistant)
  (_final: prev: {
    # keep-sorted start
    ai-robots-txt = prev.callPackage ./ai-robots-txt.nix { };
    amazon = prev.callPackage ./amazon.nix { };
    awakened-poe-trade = prev.callPackage ./awakened-poe-trade.nix { };
    betterfox = prev.callPackage ./betterfox.nix { };
    deacsm = prev.callPackage ./deacsm.nix { };
    dedrm = prev.callPackage ./dedrm.nix { };
    disneyplus = prev.callPackage ./disney.nix { };
    goldfish = prev.callPackage ./goldfish.nix { };
    habitica = prev.callPackage ./habitica { };
    koreader-sync = prev.callPackage ./koreader-sync.nix { };
    mongodb-bin = prev.callPackage ./mongodb-bin.nix { };
    mongodb-server-src = prev.callPackage ./mongodb-server.nix { };
    mongosh-src = prev.callPackage ./mongosh.nix { };
    sd-switch = prev.callPackage ./sd-switch.nix { };
    signal-to-blog = prev.callPackage ./signal-to-blog.nix { };
    soulver-cpp = prev.callPackage ./soulver-cpp.nix { };
    yt-dlp-get-pot = prev.callPackage ./yt-dlp-get-pot.nix { };
    ytdlp-pot-provider = prev.callPackage ./ytdlp-pot-provider.nix { };
    zsh-histdb = prev.callPackage ./zsh-histdb.nix { };
    zsh-histdb-skim = prev.callPackage ./zsh-histdb-skim.nix { };
    # keep-sorted end

    neovim-clean = prev.neovim-unwrapped.overrideAttrs (
      _neovimFinal: neovimPrev: {
        nativeBuildInputs = (neovimPrev.nativeBuildInputs or [ ]) ++ [ prev.makeWrapper ];
        postInstall = (neovimPrev.postInstall or "") + ''
          wrapProgram $out/bin/nvim --add-flags "--clean"
        '';
      }
    );
    path-of-building = prev.path-of-building.overrideAttrs (old: {
      postFixup = (old.postFixup or "") + ''
        wrapProgram $out/bin/pobfrontend \
          --set QT_QPA_PLATFORM xcb
      '';
    });

    # pythonPackagesExtensions = prev.pythonPackagesExtensions ++ [
    #   (_pythonFinal: _pythonPrev: {
    #   })
    # ];
  })
]
