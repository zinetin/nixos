{ pkgs, ... }:

{
  services.ollama = {
    enable = true;
    package = pkgs.ollama-cuda;   # use the NVIDIA GPU
    host = "0.0.0.0";
    port = 11434;
    environmentVariables = {
      # Free the GPU memory 5 minutes after the last request,
      # so a loaded model doesn't slow your games down
      OLLAMA_KEEP_ALIVE = "5m";
    };
  };

  nix.settings = {
    extra-substituters = [ "https://cache.nixos-cuda.org" ];
    extra-trusted-public-keys = [ "cache.nixos-cuda.org:74DUi4Ye579gUqzH4ziL9IyiJBlDpMRn9MBN8oNan9M=" ];
  };

  # Ollama has no login of its own, so only allow it over Tailscale
  networking.firewall.interfaces.tailscale0.allowedTCPPorts = [ 11434 ];
}
