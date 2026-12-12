{ pkgs }:
pkgs.buildNpmPackage {
  pname = "takt";
  version = "unstable-2026-12-12";

  src = pkgs.fetchFromGitHub {
    owner = "nrslib";
    repo = "takt";
    rev = "117c2794bdf1c2b45c1dba64b0a8053883c2c3f5";
    hash = "sha256-yvv4V2ObonwRNZGIPz+/kS5TV4niK4rTJGqSsvyJeqI=";
  };

  npmDepsFetcherVersion = 2;
  npmDepsHash = "sha256-U7mYVLIr8h6YGSaTEExuGPzPJyNV9bhZwmwaaghH800=";

  # playwright の postinstall がビルド時にブラウザをダウンロードしようとして失敗するため抑止
  PLAYWRIGHT_SKIP_BROWSER_DOWNLOAD = "1";
  PLAYWRIGHT_SKIP_VALIDATE_HOST_REQUIREMENTS = "true";

  meta = {
    description = "Agent orchestration framework";
    homepage = "https://github.com/nrslib/takt";
  };
}
