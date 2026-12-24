{
  config,
  user,
  ...
}:
{
  programs.git = {
    enable = true;
    config = {
      user.name = "megapixel-code";
      user.email = "chainemegapixel@gmail.com";
      init.defaultBranch = "main";
      credential.helper = "store";
      alias = {
        co = "checkout";
        br = "branch";
        ci = "commit";
        st = "status";
        pr = "pull --rebase";
        pf = "push --force-with-lease";
        rb = "rebase --interactive";
      };
    };
  };

  sops.secrets."git/github-credentials" = {
    path = "${config.my.paths.xdg.config_home}/git/credentials";
    owner = user;
  };
}
