{ pkgs }:
pkgs.buildNpmPackage {
  pname = "takt";
  version = "unstable-2026-12-17";

  src = pkgs.fetchFromGitHub {
    owner = "nrslib";
    repo = "takt";
    rev = "f81baf75f1d19b0a6f9c9403374a344c75342d00";
    hash = "sha256-Mh+v3V7DsN02HxMi33zxJhdXskSvFIhK/5V7Ipnl6rw=";
  };

  npmDepsFetcherVersion = 2;
  npmDepsHash = "sha256-0PDF/XLu1L0voFM6L7+54/QHNQlIZAE2sWN+cxhQcZY=";

  # playwright の postinstall がビルド時にブラウザをダウンロードしようとして失敗するため抑止
  PLAYWRIGHT_SKIP_BROWSER_DOWNLOAD = "1";
  PLAYWRIGHT_SKIP_VALIDATE_HOST_REQUIREMENTS = "true";

  meta = {
    description = "Agent orchestration framework";
    homepage = "https://github.com/nrslib/takt";
  };
}
