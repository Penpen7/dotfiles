{ pkgs }:
pkgs.buildNpmPackage {
  pname = "takt";
  version = "unstable-2026-12-15";

  src = pkgs.fetchFromGitHub {
    owner = "nrslib";
    repo = "takt";
    rev = "354ac9d8ca1480bfbc02a0a86dfb4deda322fda1";
    hash = "sha256-BoT9ATe81FtX3aVFp/guzEvaDdkLqFBNav9bFmMCdcM=";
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
