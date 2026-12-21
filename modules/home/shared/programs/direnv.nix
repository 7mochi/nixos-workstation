_:

{
  flake.modules.homeManager.direnv = {
    programs.direnv = {
      config = {
        global = {
          hide_env_diff = true;
          warn_timeout = "1m";
        };
      };
      enable = true;
      nix-direnv.enable = true;
    };
  };
}
