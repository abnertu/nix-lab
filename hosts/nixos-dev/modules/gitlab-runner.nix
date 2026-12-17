# Dedicated rootless Podman GitLab Runners; NixOS allocates their UIDs and sub-IDs.
{ inputs, ... }:
{
  imports = [ inputs.gitlab-runnerctl.nixosModules.default ];

  services.gitlab-runnerctl = {
    enable = true;

    settings = {
      provider = "gitlab";
      gitlab = {
        url = "https://gitlab.wke.csie.ncnu.edu.tw";
        health_url = "https://gitlab.wke.csie.ncnu.edu.tw/users/sign_in";
      };
    };

    instances = {
      frontend.template = "frontend";
      dotnet.template = "dotnet";
      i3s.template = "fullstack";
    };
  };
}
