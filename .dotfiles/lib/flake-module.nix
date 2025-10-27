{ inputs, ... }: {
  # This module sets up common flake configuration

  perSystem = { pkgs, system, ... }: {
    _module.args.pkgs = import inputs.nixpkgs {
      inherit system;
      config = {
        allowUnfree = true;
        allowUnfreePredicate = _: true;
      };
      overlays = [
        inputs.devshell.overlays.default
        # Note: overlays will be added when available
      ];
    };
  };
}