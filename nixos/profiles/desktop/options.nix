{config, lib, ...}:

{
  desktop = lib.mkDefault "end4";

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
