{ pkgs }:
pkgs.buildNpmPackage {
  pname = "takt";
  version = "unstable-2026-12-16";

  src = pkgs.fetchFromGitHub {
    owner = "nrslib";
    repo = "takt";
    rev = "361830478f1eeb4c4e5b02e2575d8f3c0ebff825";
    hash = "sha256-GLxt8Wioeabzg6JdOeS/7bFdt+bGpWuVkWhkLQX9LJo=";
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
