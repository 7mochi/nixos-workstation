{
  flake.modules.homeManager.git =
    { identity, ... }:

    {
      programs = {
        delta = {
          enable = true;
          enableGitIntegration = true;
        };
        gh = {
          enable = true;
          settings.git_protocol = "ssh";
        };
        git = {
          enable = true;
          ignores = [
            ".direnv/"
            ".envrc.local"
            ".DS_Store"
            "node_modules/"
            "dist/"
            "build/"
            ".turbo/"
            ".next/"
            ".nuxt/"
            "coverage/"
          ];
          settings = {
            alias = {
              a = "add";
              br = "branch";
              ci = "commit";
              co = "checkout";
              lg = "log --graph --pretty=format:'%C(auto)%h%Creset %C(cyan)%ad%Creset %C(auto)%d%Creset %s %C(dim white)- %an%Creset' --date=short";
              st = "status --short --branch";
            };
            branch.sort = "-committerdate";
            column.ui = "auto";
            core.editor = "nano";
            diff.algorithm = "histogram";
            init.defaultBranch = "master";
            merge.conflictStyle = "zdiff3";
            pull.rebase = true;
            push.autoSetupRemote = true;
            rebase.autoStash = true;
            rerere.enabled = true;
            tag.sort = "version:refname";
            user.email = identity.email;
            user.name = identity.gitName;
          };
        };
      };
    };
}
