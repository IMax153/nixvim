{ inputs, ... }:
{
  nixpkgs.overlays = [
    (_final: prev: {
      unstable = import inputs.nixpkgs {
        inherit (prev) system;
        config.allowUnfree = true;
      };
    })
  ];
}
