{ pkgs }:
pkgs.tmuxPlugins.tmux-powerline.overrideAttrs (_: {
  version = "unstable-2026-12-02";
  src = pkgs.fetchFromGitHub {
    owner = "erikw";
    repo = "tmux-powerline";
    rev = "84c3d7421586636f2312f56bbc01b5a7d706de1a";
    hash = "sha256-mvm8ckihdnp2ucZeiXi5jJfnErn0/KlFAgtlEizwyDQ=";
  };
})
