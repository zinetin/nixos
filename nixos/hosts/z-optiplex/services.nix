{...}:

{
  imports = [
    ../../profiles/server/configuration.nix
    ../../profiles/server/services/caddy.nix
    ../../profiles/server/services/cloudflared.nix
    ../../profiles/server/services/jellyfin.nix
    ../../profiles/server/services/navidrome.nix
  ];
}
