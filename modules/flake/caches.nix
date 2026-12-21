{ lib, ... }:

{
  config = {
    caches = {
      lantian = {
        key = "lantian:WVGO7vsRMSEN+h7Lp7kv6SAmrkEXgUGbbXm7jMDjBuQ=";
        url = "https://cache.lantian.pub/lantian";
      };
      niri = {
        key = "niri.cachix.org-1:Wv0OmO7PsuocRKzfDoJ3mulSl7Z6oezYhGhR+3W2964=";
        url = "https://niri.cachix.org";
      };
      nix-community = {
        key = "nix-community.cachix.org-1:mB9FSh9qf2dCimDSUo8Zy7bkq5CX+/rkCWyvRCYg3Fs=";
        url = "https://nix-community.cachix.org";
      };
      noctalia = {
        key = "noctalia.cachix.org-1:pCOR47nnMEo5thcxNDtzWpOxNFQsBRglJzxWPp3dkU4=";
        url = "https://noctalia.cachix.org";
      };
      numtide = {
        key = "niks3.numtide.com-1:DTx8wZduET09hRmMtKdQDxNNthLQETkc/yaX7M4qK0g=";
        url = "https://cache.numtide.com";
      };
    };
  };
  options.caches = lib.mkOption {
    default = { };
    description = "Binary caches, keyed by name, shared between Nix and flake.nix.";
    type = lib.types.attrsOf (
      lib.types.submodule {
        options = {
          key = lib.mkOption { type = lib.types.str; };
          url = lib.mkOption { type = lib.types.str; };
        };
      }
    );
  };
}
