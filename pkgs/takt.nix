{ pkgs }:
pkgs.buildNpmPackage {
  pname = "takt";
  version = "unstable-2026-12-22";

  src = pkgs.fetchFromGitHub {
    owner = "nrslib";
    repo = "takt";
    rev = "301d8ca3d7e8d104dc41a4cf3d909a3d01c0eff2";
    hash = "sha256-vtEIrjzxPamN7TwAxD4n+V4PIl5PbYeZtE7DG4uLWS8=";
  };

  npmDepsFetcherVersion = 2;
  npmDepsHash = "sha256-UQWmW28sxzx8oVH3JLrtWzGiO2Pz+m17RiTp1EmwalI=";

  # playwright の postinstall がビルド時にブラウザをダウンロードしようとして失敗するため抑止
  PLAYWRIGHT_SKIP_BROWSER_DOWNLOAD = "1";
  PLAYWRIGHT_SKIP_VALIDATE_HOST_REQUIREMENTS = "true";

  meta = {
    description = "Agent orchestration framework";
    homepage = "https://github.com/nrslib/takt";
  };
}
