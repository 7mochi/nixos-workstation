{ inputs, ... }:

{
  flake.modules.homeManager.zword =
    {
      config,
      lib,
      pkgs,
      ...
    }:

    let
      zword = inputs.zword.packages.${pkgs.stdenv.hostPlatform.system}.zword;
      zwordHome = "${config.home.homeDirectory}/zword";
    in
    {
      home.packages = [ zword ];

      home.activation.zwordDirs = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
        mkdir -p "${zwordHome}/store" "${zwordHome}/samples"
      '';
    };
}
