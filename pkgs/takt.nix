{ pkgs }:
pkgs.buildNpmPackage {
  pname = "takt";
  version = "unstable-2026-12-17";

  src = pkgs.fetchFromGitHub {
    owner = "nrslib";
    repo = "takt";
    rev = "ec067821ab960d6df9cb4186f4a75868af11d448";
    hash = "sha256-i/bPMAcTUk+Ht9AFNmuqcEH6TpYPHfjM0XzyF0a+eO0=";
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
