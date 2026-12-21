final: _prev:

{
  local = final.lib.filesystem.packagesFromDirectoryRecursive {
    inherit (final) callPackage newScope;
    directory = ../pkgs;
  };
}
