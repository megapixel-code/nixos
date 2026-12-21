{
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
    };
  };

  sops.secrets."git/github-credentials" = {
    path = "/home/${user}/.config/git/credentials"; # TODO: add xdg paths
    owner = user;
  };
}
