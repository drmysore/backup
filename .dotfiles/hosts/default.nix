inputs:
let
  inherit (inputs.nixpkgs) lib;

  mkHost = name: system: preset: extraModules: lib.nixosSystem {
    inherit system;
    specialArgs = { inherit inputs; };
    modules = [
      ../modules/nixos/presets/${preset}.nix
      ./${name}
    ] ++ extraModules;
  };
in
{
  # Your current system (can be customized per hostname)
  nixos = mkHost "nixos" "x86_64-linux" "minimal" [];

  # Different presets you can switch to
  minimal = mkHost "nixos" "x86_64-linux" "minimal" [];
  desktop = mkHost "nixos" "x86_64-linux" "desktop" [];
  development = mkHost "nixos" "x86_64-linux" "development" [];
  complete = mkHost "nixos" "x86_64-linux" "complete" [];

  # You can add more hosts here
  # laptop = mkHost "laptop" "x86_64-linux" "desktop" [];
  # workstation = mkHost "workstation" "x86_64-linux" "complete" [];
}