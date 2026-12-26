{ pkgs }:
pkgs.buildNpmPackage {
  pname = "takt";
  version = "unstable-2026-12-25";

  src = pkgs.fetchFromGitHub {
    owner = "nrslib";
    repo = "takt";
    rev = "75fc2c6e58da1b7c7458a2259e9b246b5e0139e0";
    hash = "sha256-0GHManDTWCpQUQi7ymncxd6ScLDyTr2QMYGKgSJsgRM=";
  };

  npmDepsFetcherVersion = 2;
  npmDepsHash = "sha256-U1QQBujkf379YMUdDmF0GNUN+rpwVNx2xUuHc2lUdj8=";

  # playwright の postinstall がビルド時にブラウザをダウンロードしようとして失敗するため抑止
  PLAYWRIGHT_SKIP_BROWSER_DOWNLOAD = "1";
  PLAYWRIGHT_SKIP_VALIDATE_HOST_REQUIREMENTS = "true";

  meta = {
    description = "Agent orchestration framework";
    homepage = "https://github.com/nrslib/takt";
  };
}
