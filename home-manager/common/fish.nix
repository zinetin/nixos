{config, ...}:

{
  programs.fish = {
    enable = true;
    shellAliases = {
      nix-fish = "nix-shell --run fish";
      bat-stat = "cat /sys/class/power_supply/BAT*/{capacity,status}";
    };

    functions = {
      # Usage: __nixos-rebuild <switch|boot|test> [host] [extra nixos-rebuild args...]
      __nixos-rebuild = ''
        set -l action $argv[1]
        set -l host (hostname)
        if set -q argv[2]; and not string match -q -- '-*' $argv[2]
          set host $argv[2]
          set argv $argv[3..-1]
        else
          set argv $argv[2..-1]
        end

        set -l flake "$HOME/.mynix#$host"

        if test "$host" = (hostname)
          sudo nixos-rebuild $action --flake $flake $argv
        else
          echo "Building $host here, deploying to root@$host over Tailscale"
          nixos-rebuild $action --flake $flake \
            --target-host root@$host --use-substitutes $argv
        end
      '';

      nrs = "__nixos-rebuild switch $argv";
      nrb = "__nixos-rebuild boot $argv";
      nrt = "__nixos-rebuild test $argv";
    };

    interactiveShellInit = ''
      for cmd in nrs nrb nrt
        complete -c $cmd -f -n '__fish_is_first_arg' \
          -a 'z-hp255 z-nitro z-nitro-wsl z-ionos z-optiplex'
      end
    '';
  };
}
