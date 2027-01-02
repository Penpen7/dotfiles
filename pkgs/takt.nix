{ pkgs }:
pkgs.buildNpmPackage {
  pname = "takt";
  version = "unstable-2027-01-02";

  src = pkgs.fetchFromGitHub {
    owner = "nrslib";
    repo = "takt";
    rev = "89d9bd019915056e113deda3fbbcdab2295ac3e8";
    hash = "sha256-bYwcSG29Z+C32QgJNhFq7gFubkurGl1d5q3fpkw5eRE=";
  };

  npmDepsFetcherVersion = 2;
  npmDepsHash = "sha256-PVC7DesT7hk9CennWduEK7tJ6t2z0NvwKnqd9TRmQw4=";

  # playwright の postinstall がビルド時にブラウザをダウンロードしようとして失敗するため抑止
  PLAYWRIGHT_SKIP_BROWSER_DOWNLOAD = "1";
  PLAYWRIGHT_SKIP_VALIDATE_HOST_REQUIREMENTS = "true";

  meta = {
    description = "Agent orchestration framework";
    homepage = "https://github.com/nrslib/takt";
  };
}
