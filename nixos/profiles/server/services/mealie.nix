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
  
  services.caddy.virtualHosts = {
    "http://mealie.zinetin.me".extraConfig = ''
      reverse_proxy 127.0.0.1:9000 {
        header_up X-Forwarded-Proto https
        transport http {
          read_timeout 1m
        }
      }
    '';
  };
}
