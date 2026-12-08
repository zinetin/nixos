{config, lib, ...}:

{
  options = {
    desktop = lib.mkOption {
      type = lib.types.enum [ "cosmic" "plasma" "halley" "iridium" "cinnamon" "end4" ];
      default = "end4";
    };
  };

  config = {
    specialisation.cosmic.configuration = {
      desktop = lib.mkForce "cosmic";
    };
    specialisation.plasma.configuration = {
      desktop = lib.mkForce "plasma";
    };
    specialisation.cinnamon.configuration = {
      desktop = lib.mkForce "cinnamon";
    };

  };
}
