inputs:
let
  inherit (inputs.nixpkgs) lib;
  inherit (inputs.home-manager.lib) homeManagerConfiguration;

  mkHome = username: hostname: extraModules: homeManagerConfiguration {
    pkgs = inputs.nixpkgs.legacyPackages.x86_64-linux;
    extraSpecialArgs = { inherit inputs; };
    modules = [
      ./${username}/${hostname}.nix
    ] ++ extraModules;
  };
in
{
  # Default user configuration
  "supreeth@nixos" = mkHome "supreeth" "nixos" [];

  # You can add more user@host combinations
  # "supreeth@laptop" = mkHome "supreeth" "laptop" [];
  # "supreeth@workstation" = mkHome "supreeth" "workstation" [];
}