pkgs: packages:
builtins.concatStringsSep "\n" (
  builtins.sort builtins.lessThan (pkgs.lib.lists.unique (map (pkg: pkg.name or "unknown") packages))
)
