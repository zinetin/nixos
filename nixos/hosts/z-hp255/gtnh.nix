# gtnh-server.nix
#
# Adds a "gtnh-server" specialisation: a headless boot entry that keeps your
# base system (users, networking/iwd, bootloader, hardware) but drops the
# whole graphical stack and runs a GregTech: New Horizons server as a
# systemd service.
#
# Usage: add this file to z-hp255's module list (HP 255 G7, 16 GB RAM),
# rebuild, then pick the "gtnh-server" entry from the boot menu.
#
# One-time setup (from any boot):
#   1. Download the GTNH *Java 17+* server pack zip from
#      https://downloads.gtnewhorizons.com/ServerPacks/
#   2. sudo mkdir -p /var/lib/gtnh
#      sudo unzip GT_New_Horizons_*_Server_Java_17-25.zip -d /var/lib/gtnh
#      sudo chown -R gtnh:gtnh /var/lib/gtnh   (after the first rebuild creates the user)
#   3. Boot into the specialisation. The service won't start until
#      lwjgl3ify-forgePatches.jar exists in /var/lib/gtnh.

{ config, lib, pkgs, ... }:

let
  dataDir  = "/var/lib/gtnh";
  # HP 255 G7 with 16 GB: ~1 GB for the headless OS, up to ~2 GB reserved for
  # the integrated Vega GPU, and headroom for the JVM's off-heap memory.
  # Going past 10G mostly just makes GC pauses longer.
  memory   = "10G";
  java     = pkgs.jdk21_headless;   # supported by the Java 17+ server pack
  port     = 25565;
  stdinFifo = "/run/gtnh.stdin";

  # Sends "stop" to the console, then blocks until the JVM exits so
  # systemd doesn't SIGKILL it mid-save (GTNH worlds take a while).
  stopScript = pkgs.writeShellScript "gtnh-stop" ''
    echo stop > ${stdinFifo}
    while kill -0 "$1" 2>/dev/null; do sleep 1; done
  '';

  # Run console commands from a shell: sudo gtnh-cmd say hello
  gtnhCmd = pkgs.writeShellScriptBin "gtnh-cmd" ''
    echo "$*" > ${stdinFifo}
  '';
in
{
  # The account and data dir live in the base config so you can unpack and
  # chown the server files from your normal desktop boot too.
  users.users.gtnh = {
    isSystemUser = true;
    group = "gtnh";
    home = dataDir;
    createHome = true;
  };
  users.groups.gtnh = { };

  specialisation.gtnh-server = {
    inheritParentConfig = true;

    configuration = {

      xdg.portal.enable = lib.mkForce false;

      system.nixos.tags = [ "gtnh-server" ];

      # ── Strip the graphical stack ──────────────────────────────────────
      # Booting to multi-user.target is the real guarantee: whatever your
      # `desktop` option enables, no greeter or session gets started.
      systemd.defaultUnit = lib.mkForce "multi-user.target";

      services.xserver.enable                         = lib.mkForce false;
      services.displayManager.enable                  = lib.mkForce false;
      services.displayManager.sddm.enable             = lib.mkForce false;
      services.displayManager.gdm.enable              = lib.mkForce false;
      services.displayManager.cosmic-greeter.enable   = lib.mkForce false;
      services.xserver.displayManager.lightdm.enable  = lib.mkForce false;
      services.desktopManager.cosmic.enable           = lib.mkForce false;
      services.desktopManager.plasma6.enable          = lib.mkForce false;
      services.desktopManager.cinnamon.enable = lib.mkForce false;
      programs.hyprland.enable                        = lib.mkForce false;

      # Desktop-only services a server doesn't need
      services.pipewire.enable  = lib.mkForce false;
      hardware.bluetooth.enable = lib.mkForce false;
      services.printing.enable  = lib.mkForce false;
      services.flatpak.enable   = lib.mkForce false;

      # ── Keep a laptop alive as a server ────────────────────────────────
      services.logind.settings.Login = {
        HandleLidSwitch              = "ignore";
        HandleLidSwitchExternalPower = "ignore";
        HandleLidSwitchDocked        = "ignore";
      };
      systemd.targets.sleep.enable        = false;
      systemd.targets.suspend.enable      = false;
      systemd.targets.hibernate.enable    = false;
      systemd.targets.hybrid-sleep.enable = false;

      # The 255 G7's 15 W Ryzen is the bottleneck for GTNH (tick rate is
      # single-thread bound), so pin the clocks high instead of letting a
      # power-saving daemon throttle them. COSMIC/Plasma pull in
      # power-profiles-daemon, which would override the governor.
      services.power-profiles-daemon.enable = lib.mkForce false;
      services.tlp.enable                   = lib.mkForce false;
      powerManagement.cpuFreqGovernor       = lib.mkForce "performance";

      # ── Remote admin ───────────────────────────────────────────────────
      services.openssh = {
        enable = true;
        settings = {
          PasswordAuthentication = true;   # add your key to users.users.<you>.openssh.authorizedKeys.keys
          PermitRootLogin = "no";
        };
      };

      networking.firewall.allowedTCPPorts = [ port ];

      environment.systemPackages = [ java gtnhCmd pkgs.tmux pkgs.htop ];

      # ── The server ─────────────────────────────────────────────────────
      # A FIFO on stdin lets ExecStop (and gtnh-cmd) talk to the console.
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
        wantedBy = [ "multi-user.target" ];
        requires = [ "gtnh.socket" ];
        after    = [ "gtnh.socket" "network-online.target" ];
        wants    = [ "network-online.target" ];

        # Don't crash-loop before the server pack has been unpacked
        unitConfig.ConditionPathExists = "${dataDir}/lwjgl3ify-forgePatches.jar";

        preStart = ''
          echo "eula=true" > eula.txt
        '';

        serviceConfig = {
          User  = "gtnh";
          Group = "gtnh";
          WorkingDirectory = dataDir;

          # Same as the pack's startserver-java9.sh, with memory set here
          ExecStart = lib.concatStringsSep " " [
            "${java}/bin/java"
            "-Xms${memory}" "-Xmx${memory}"
            "-Dfml.readTimeout=180"
            "-XX:+UseG1GC" "-XX:MaxGCPauseMillis=100"
            "-XX:+AlwaysPreTouch"   # commit the whole heap at start, no mid-game stalls
            "@java9args.txt"
            "-jar" "lwjgl3ify-forgePatches.jar"
            "nogui"
          ];
          ExecStop = "${stopScript} $MAINPID";

          StandardInput  = "socket";
          StandardOutput = "journal";
          StandardError  = "journal";

          Restart         = "on-failure";
          RestartSec      = 10;
          TimeoutStartSec = "10min";   # first world gen is slow
          TimeoutStopSec  = "5min";

          # Hardening
          NoNewPrivileges = true;
          PrivateTmp      = true;
          ProtectHome     = true;
          ProtectSystem   = "strict";
          ReadWritePaths  = [ dataDir ];
        };
      };
    };
  };
}
