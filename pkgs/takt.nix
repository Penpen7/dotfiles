{ pkgs }:
pkgs.buildNpmPackage {
  pname = "takt";
  version = "unstable-2026-12-05";

  src = pkgs.fetchFromGitHub {
    owner = "nrslib";
    repo = "takt";
    rev = "c4d8183191b593887f4bdac59ad8f1da573086c2";
    hash = "sha256-EJC9dM9H77weTP3B4cnOkJDEMLpMm9zN2TtQjes5Drg=";
  };

  npmDepsFetcherVersion = 2;
  npmDepsHash = "sha256-1aJnzAnng2YeWUIuQ/BOXFOlosQd82gPMeXupaHHqqo=";

  # playwright の postinstall がビルド時にブラウザをダウンロードしようとして失敗するため抑止
  PLAYWRIGHT_SKIP_BROWSER_DOWNLOAD = "1";
  PLAYWRIGHT_SKIP_VALIDATE_HOST_REQUIREMENTS = "true";

  meta = {
    description = "Agent orchestration framework";
    homepage = "https://github.com/nrslib/takt";
  };
}
