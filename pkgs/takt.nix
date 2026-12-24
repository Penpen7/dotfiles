{ pkgs }:
pkgs.buildNpmPackage {
  pname = "takt";
  version = "unstable-2026-12-24";

  src = pkgs.fetchFromGitHub {
    owner = "nrslib";
    repo = "takt";
    rev = "111e02826ecd5239d1693518770805aafb5319b8";
    hash = "sha256-KwuO2ZuIaTDZqAaaZR43eprGwtaml/R206ztgI58+eI=";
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
