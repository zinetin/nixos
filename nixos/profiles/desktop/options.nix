{config, lib, ...}:

{
  desktop = lib.mkDefault "end4";

  specialisation = {
    cosmic.configuration.desktop = lib.mkForce "cosmic";
    plasma.configuration.desktop = lib.mkForce "plasma";
    cinnamon.configuration.desktop = lib.mkForce "cinnamon";
    minimal.configuration = {
      desktop = lib.mkForce "minimal";
      services.flatpak.enable = lib.mkForce false;
    };
  };
}
