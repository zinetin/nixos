{config, inputs, pkgs, lib, ...}:

let
  sddm-astronaut = (pkgs.sddm-astronaut.override {
    embeddedTheme = "pixel_sakura";
  });
in 
{
  imports = [
    inputs.iridium.nixosModules.default
    inputs.end4nix.nixosModules.default
  ];

  environment.systemPackages = [
    sddm-astronaut
  ];

  services.desktopManager.plasma6.enable = config.desktop == "plasma";
  services.desktopManager.cosmic.enable = config.desktop == "cosmic";

  services = {
    xserver.enable = config.desktop != "minimal";
    libinput.enable = true;
    desktopManager.cinnamon.enable = config.desktop == "cinnamon";
  };

  services.displayManager = lib.mkIf (config.desktop == "end4") {
    autoLogin = {
      enable = true;
      user = "szintrin";
    };
    defaultSession = "hyprland";   # the name from step 1
  };


# Hopefully get rid of animations in cosmic
  nixpkgs.overlays = [
    (final: prev: {
     cosmic-comp = prev.cosmic-comp.overrideAttrs (oldAttrs: {
         postPatch = ''
         ${oldAttrs.postPatch or ""}
         find src/shell -type f -name "*.rs" -exec sed -i \
         's/Duration::from_millis([0-9]\+)/Duration::from_millis(1)/g' {} \;
         sed -i 's/pub const SSD_HEIGHT: i32 = 36;/pub const SSD_HEIGHT: i32 = 0;/g' \
         src/shell/element/window.rs
         '';

         env = (oldAttrs.env or {}) // {
           CARGO_PROFILE_RELEASE_LTO = "thin";
           CARGO_PROFILE_RELEASE_CODEGEN_UNITS = "16";
         };
         });
     })
  ];

  programs = {
#    hyprland.enable = true;

#    halley = {
#      enable = true;
#      package = inputs.halley.packages.${pkgs.system}.halley-unstable;
#    };

    iridium.enable = config.desktop == "iridium";

    end4.enable = config.desktop == "end4";
  };



  services.displayManager = {
    cosmic-greeter.enable = config.desktop == "cosmic";
    sddm = {
      enable = !(lib.elem config.desktop ["cosmic" "minimal"]);
      wayland.enable = true;
      extraPackages = with pkgs; [
        kdePackages.qtmultimedia
      ];
      theme = "sddm-astronaut-theme";
    };
  };

#  services.displayManager.ly = {
#    enable = true;
#
#    settings = {
#      animation = "dur_file";
#
#      animation_frame_delay = 50;
#
#      dur_file_path = toString ./blackhole-smooth-240x67.dur;
#
#      dur_offset_alignment = "center";
#
#      full_color = true;
#
#      save = true;
#      
#      load = true;
#    };
#  };
}
