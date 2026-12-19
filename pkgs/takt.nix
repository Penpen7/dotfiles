{ pkgs }:
pkgs.buildNpmPackage {
  pname = "takt";
  version = "unstable-2026-12-18";

  src = pkgs.fetchFromGitHub {
    owner = "nrslib";
    repo = "takt";
    rev = "2ae685cfa0e5c86d8a29c25f690a7826a0a8e51a";
    hash = "sha256-9EMyvqRiQ9IcCiEUUCz5JEUv+99yfqy3hvFZ+l+ZA9c=";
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
