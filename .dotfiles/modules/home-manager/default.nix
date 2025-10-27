{ lib, ... }:

with lib;

{
  imports = [
    ./options.nix
    ./programs
    ./shell
    ./development
  ];
}