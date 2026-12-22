# GregTech: New Horizons server.
#
# Normal desktop: not started automatically.
#   sudo systemctl start gtnh     /   sudo systemctl stop gtnh
#   journalctl -fu gtnh           (watch the console)
#   sudo gtnh-cmd say hello       (run a console command)
#
# "gtnh-server" boot entry: headless, starts at boot, more memory, full CPU.
#
# One-time setup:
#   1. Download the GTNH Java 17+ server pack from
#      https://downloads.gtnewhorizons.com/ServerPacks/
#   2. sudo unzip GT_New_Horizons_*_Server_Java_17-25.zip -d /var/lib/gtnh
#      sudo chown -R gtnh:gtnh /var/lib/gtnh

{ config, lib, pkgs, ... }:

let
  dataDir   = "/var/lib/gtnh";
  java      = pkgs.jdk21_headless;
  port      = 25565;
  stdinFifo = "/run/gtnh.stdin";

  stopScript = pkgs.writeShellScript "gtnh-stop" ''
    echo stop > ${stdinFifo}
    while kill -0 "$1" 2>/dev/null; do sleep 1; done
  '';

  gtnhCmd = pkgs.writeShellScriptBin "gtnh-cmd" ''
    echo "$*" > ${stdinFifo}
  '';

  execStart = memory: lib.concatStringsSep " " [
    "${java}/bin/java"
    "-Xms${memory}" "-Xmx${memory}"
    "-Dfml.readTimeout=180"
    "-XX:+UseG1GC" "-XX:MaxGCPauseMillis=100"
    "-XX:+AlwaysPreTouch"
    "@java9args.txt"
    "-jar" "lwjgl3ify-forgePatches.jar"
    "nogui"
  ];
in
{
  users.users.gtnh = {
    isSystemUser = true;
    group = "gtnh";
    home = dataDir;
    createHome = true;
  };
  users.groups.gtnh = { };

  environment.systemPackages = [ gtnhCmd ];
  networking.firewall.allowedTCPPorts = [ port ];

  # ── The server (available in every boot) ────────────────────────────
  systemd.sockets.gtnh = {
    bindsTo = [ "gtnh.service" ];
    socketConfig = {
      ListenFIFO   = stdinFifo;
      SocketMode   = "0660";
      SocketUser   = "gtnh";
      SocketGroup  = "gtnh";
      RemoveOnStop = true;
      FlushPending = true;
    };
  };

  systemd.services.gtnh = {
    description = "GregTech: New Horizons server";
    # Not in wantedBy: on the desktop it only runs when you start it
    requires = [ "gtnh.socket" ];
    after    = [ "gtnh.socket" "network-online.target" ];
    wants    = [ "network-online.target" ];

    unitConfig.ConditionPathExists = "${dataDir}/lwjgl3ify-forgePatches.jar";

    preStart = ''
      echo "eula=true" > eula.txt
    '';

    serviceConfig = {
      User  = "gtnh";
      Group = "gtnh";
      WorkingDirectory = dataDir;

      ExecStart = execStart "6G";
      ExecStop  = "${stopScript} $MAINPID";

      # Desktop mode: your apps get the CPU first, and the server can't
      # use so much memory that the laptop starts swapping
      CPUWeight = 50;
      Nice      = 5;
      MemoryMax = "8G";

      StandardInput  = "socket";
      StandardOutput = "journal";
      StandardError  = "journal";

      Restart         = "on-failure";
      RestartSec      = 10;
      TimeoutStartSec = "10min";
      TimeoutStopSec  = "5min";

      NoNewPrivileges = true;
      PrivateTmp      = true;
      ProtectHome     = true;
      ProtectSystem   = "strict";
      ReadWritePaths  = [ dataDir ];
    };
  };

  # ── Dedicated headless mode ─────────────────────────────────────────
  specialisation.gtnh-server = {
    inheritParentConfig = true;

    configuration = {
      system.nixos.tags = [ "gtnh-server" ];
      xdg.portal.enable = lib.mkForce false;

      systemd.defaultUnit = lib.mkForce "multi-user.target";

      services.xserver.enable                         = lib.mkForce false;
      services.displayManager.enable                  = lib.mkForce false;
      services.displayManager.sddm.enable             = lib.mkForce false;
      services.displayManager.gdm.enable              = lib.mkForce false;
      services.displayManager.cosmic-greeter.enable   = lib.mkForce false;
      services.xserver.displayManager.lightdm.enable  = lib.mkForce false;
      services.desktopManager.cosmic.enable           = lib.mkForce false;
      services.desktopManager.plasma6.enable          = lib.mkForce false;
      services.desktopManager.cinnamon.enable         = lib.mkForce false;
      programs.hyprland.enable                        = lib.mkForce false;

      services.pipewire.enable  = lib.mkForce false;
      hardware.bluetooth.enable = lib.mkForce false;
      services.printing.enable  = lib.mkForce false;
      services.flatpak.enable   = lib.mkForce false;

      services.logind.settings.Login = {
        HandleLidSwitch              = "ignore";
        HandleLidSwitchExternalPower = "ignore";
        HandleLidSwitchDocked        = "ignore";
      };
      systemd.targets.sleep.enable        = false;
      systemd.targets.suspend.enable      = false;
      systemd.targets.hibernate.enable    = false;
      systemd.targets.hybrid-sleep.enable = false;

      services.power-profiles-daemon.enable = lib.mkForce false;
      services.tlp.enable                   = lib.mkForce false;
      powerManagement.cpuFreqGovernor       = lib.mkForce "performance";

      environment.systemPackages = [ pkgs.tmux pkgs.htop ];

      # Start at boot, with the full memory and no CPU limits
      systemd.services.gtnh = {
        wantedBy = [ "multi-user.target" ];
        serviceConfig = {
          ExecStart = lib.mkForce (execStart "10G");
          CPUWeight = lib.mkForce 100;
          Nice      = lib.mkForce 0;
          MemoryMax = lib.mkForce "infinity";
        };
      };
    };
  };
}
