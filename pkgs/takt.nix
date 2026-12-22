{ pkgs }:
pkgs.buildNpmPackage {
  pname = "takt";
  version = "unstable-2026-12-22";

  src = pkgs.fetchFromGitHub {
    owner = "nrslib";
    repo = "takt";
    rev = "5637b1e6c905c1237dd4c0019ea902186addbe2c";
    hash = "sha256-L6RZuy1AKg/E+jRd58DguE7ep36JYrHOHjBh22YCkZg=";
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
