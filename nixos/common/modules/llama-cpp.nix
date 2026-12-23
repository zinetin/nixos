{ lib, pkgs, ... }:

let
  models = "/var/lib/llama-models";
in
{
  services.llama-cpp = {
    enable = true;
    package = pkgs.llama-cpp.override { cudaSupport = true; };

    # The first of the two files. llama.cpp loads the second one
    # (the n-gram table) by itself, and reads it from the SSD as needed.
    model = "${models}/qwen4/UD-Q4_K_XL/Qwen4-35B-A3B-UD-Q4_K_XL-00001-of-00002.gguf";

    host = "0.0.0.0";
    port = 8080;
    extraFlags = [
      "--n-gpu-layers" "99"   # everything on the GPU...
      "--n-cpu-moe" "99"      # ...except the experts, which stay in RAM
      "--ctx-size" "8192"
      "--flash-attn" "on"
      "--jinja"               # use the model's own chat format
    ];
  };

  # Only runs when you start it:  sudo systemctl start llama-cpp
  systemd.services.llama-cpp.wantedBy = lib.mkForce [ ];

  systemd.tmpfiles.rules = [ "d ${models} 0755 szintrin users -" ];

  # Reachable over Tailscale only
  networking.firewall.interfaces.tailscale0.allowedTCPPorts = [ 8080 ];
}
