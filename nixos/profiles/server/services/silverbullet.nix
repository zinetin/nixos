{ ... }:

{
  # Logins are kept in SilverBullet's own data folder, so none are set here.
  services.silverbullet = {
    enable = true;
    listenAddress = "127.0.0.1";
    listenPort = 3000;
  };
}
