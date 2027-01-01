{ pkgs, ... }:

{
  fileSystems."/srv/media" = {
    device = "/dev/disk/by-label/media";
    fsType = "ext4";
    options = [ "nofail" "x-systemd.device-timeout=10s" ];
  };

  fileSystems."/srv/storage" = {
    device = "/dev/disk/by-label/storage";
    fsType = "ext4";
    options = [ "nofail" "x-systemd.device-timeout=10s" ];
  };

  systemd.tmpfiles.rules = [
    "d /srv/media/music  0755 szintrin users -"
    "d /srv/media/videos 0755 szintrin users -"
    "d /srv/media/audiobooks 0755 szintrin users -"
    "d /srv/media/podcasts 0755 szintrin users -"
    "d '/srv/media/videos/Films'       2775 szintrin users -"
    "d '/srv/media/videos/Anime Films' 2775 szintrin users -"
    "d '/srv/media/videos/Shows'       2775 szintrin users -"
    "d '/srv/media/videos/Anime'       2775 szintrin users -"
    "d '/srv/media/videos/Unsorted'    2775 szintrin users -"
  ];

  # Don't start the apps against empty folders if a drive is missing
  systemd.services.navidrome.unitConfig.RequiresMountsFor = "/srv/media";
  systemd.services.jellyfin.unitConfig.RequiresMountsFor = "/srv/media";

  # Intel QuickSync / VAAPI for Jellyfin transcoding
  hardware.graphics = {
    enable = true;
    extraPackages = [ pkgs.intel-media-driver ];
  };
  users.users.jellyfin.extraGroups = [ "render" "video" ];
}
