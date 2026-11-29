{ pkgs, ... }:
{
  hm.programs.yt-dlp = {
    enable = true;
    extraConfig = ''
      --restrict-filenames
      -P "temp:~/tmp"
      -P "~/videos"
      -o "%(epoch>%Y-%m-%dT%H:%M:%SZ)s%(uploader)s_%(title)s.%(ext)s"
    '';
    settings = {
      sponsorblock-remove = "sponsor";
      sponsorblock-mark = "all";
      cookies-from-browser = "firefox";
    };
  };
  hm.home.packages = [ pkgs.ytdlp-pot-provider ];
  hm.xdg.configFile.yt-dlp-get-pot = {
    source = "${pkgs.yt-dlp-get-pot}/share/yt-dlp/plugins/yt-dlp-get-pot";
    target = "yt-dlp/plugins/yt-dlp-get-pot";
  };
  hm.xdg.configFile.bgutil-ytdlp-pot-provider = {
    source = pkgs.ytdlp-pot-provider.plugin;
    target = "yt-dlp/plugins/bgutil-ytdlp-pot-provider";
  };
}
