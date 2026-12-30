{ pkgs, ... }:

{
  # Checks your Audible accounts for new books and downloads them,
  # every night at about 03:30.
  systemd.services.libation = {
    description = "Libation: download new Audible books";
    wants = [ "network-online.target" ];
    after = [ "network-online.target" ];
    unitConfig.RequiresMountsFor = "/srv/media";

    path = [ pkgs.libation ];
    environment.LIBATION_FILES_DIR = "/home/szintrin/libation";

    serviceConfig = {
      Type = "oneshot";
      User = "szintrin";
      Group = "users";
      UMask = "0002";              # downloaded books stay group-writable
      Nice = 10;                   # gives way to Jellyfin and the rest
      IOSchedulingClass = "idle";
      TimeoutStartSec = "6h";
    };

    script = ''
      libationcli scan
      libationcli liberate --limit-gb 20
    '';
  };

  systemd.timers.libation = {
    wantedBy = [ "timers.target" ];
    timerConfig = {
      OnCalendar = "*-*-* 03:30";
      RandomizedDelaySec = "30m";
      Persistent = true;           # if the Optiplex was off at 03:30, run when it's next on
    };
  };
}
