{ ... }:

{
  services.mealie = {
    enable = true;
    listenAddress = "127.0.0.1";
    port = 9000;
    settings = {
      BASE_URL = "https://mealie.zinetin.me";
      ALLOW_SIGNUP = false;
      TZ = "Europe/London";
    };
  };
}
