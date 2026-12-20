{ lib, ... }:

{
  options.caches = lib.mkOption {
    default = { };
    description = "Binary caches, keyed by name, shared between Nix and flake.nix.";
    type = lib.types.attrsOf (
      lib.types.submodule {
        options = {
          url = lib.mkOption { type = lib.types.str; };
          key = lib.mkOption { type = lib.types.str; };
        };
      }
    );
  };

  config = {
    caches = {
      niri = {
        url = "https://niri.cachix.org";
        key = "niri.cachix.org-1:Wv0OmO7PsuocRKzfDoJ3mulSl7Z6oezYhGhR+3W2964=";
      };
      noctalia = {
        url = "https://noctalia.cachix.org";
        key = "noctalia.cachix.org-1:pCOR47nnMEo5thcxNDtzWpOxNFQsBRglJzxWPp3dkU4=";
      };
      numtide = {
        url = "https://cache.numtide.com";
        key = "niks3.numtide.com-1:DTx8wZduET09hRmMtKdQDxNNthLQETkc/yaX7M4qK0g=";
      };
      lantian = {
        url = "https://cache.lantian.pub/lantian";
        key = "lantian:WVGO7vsRMSEN+h7Lp7kv6SAmrkEXgUGbbXm7jMDjBuQ=";
      };
      nix-community = {
        url = "https://nix-community.cachix.org";
        key = "nix-community.cachix.org-1:mB9FSh9qf2dCimDSUo8Zy7bkq5CX+/rkCWyvRCYg3Fs=";
      };
    };
  };
}
