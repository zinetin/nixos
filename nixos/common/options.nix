{config, lib, ...}:

{
  options = {
    desktop = lib.mkOption {
      type = lib.types.enum [ "cosmic" "plasma" "halley" "iridium" "cinnamon" "end4" "minimal" ];
      default = "minimal";
    };
  };
}
