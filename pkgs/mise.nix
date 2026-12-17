{ pkgs }:
let
  version = "2026.12.10";

  # nixpkgs の mise は Rust ソースからビルドされてしまうため、
  # GitHub Releases のビルド済みバイナリを取得してビルドを回避する。
  plat =
    {
      aarch64-darwin = {
        asset = "macos-arm64";
        sha256 = "45d5e43764a2382a7e8eb32341d38b5d1fd7269eb3208ded959fdf02a6c06c50";
      };
      x86_64-darwin = {
        asset = "macos-x64";
        sha256 = "e9747a87fd5636fadf2679f5e7c7b42e8825e4307225f30bb5bcbd60352e1075";
      };
      aarch64-linux = {
        asset = "linux-arm64";
        sha256 = "a80d4acd501f0e48daee4d6575d77fbcc73148d6fbef2f95d2c4777e3f13cc57";
      };
      x86_64-linux = {
        asset = "linux-x64";
        sha256 = "05e5e54d05d5babc491f7eae3173a55d73a17101c0391d0d9102b09578db1119";
      };
    }
    .${pkgs.stdenv.hostPlatform.system}
      or (throw "mise: unsupported system ${pkgs.stdenv.hostPlatform.system}");
in
pkgs.stdenvNoCC.mkDerivation {
  pname = "mise";
  inherit version;

  src = pkgs.fetchurl {
    url = "https://github.com/jdx/mise/releases/download/v${version}/mise-v${version}-${plat.asset}.tar.gz";
    inherit (plat) sha256;
  };

  # Linux ではダウンロードしたバイナリの interpreter を修正する。
  nativeBuildInputs = pkgs.lib.optionals pkgs.stdenv.isLinux [ pkgs.autoPatchelfHook ];

  # ルートに LICENSE / README.md を置くと buildEnv で他パッケージと衝突するため、
  # bin と share のみ展開し、LICENSE は share/doc 配下へ移す。
  installPhase = ''
    runHook preInstall
    mkdir -p $out
    cp -r ./bin ./share $out/
    install -Dm644 ./LICENSE $out/share/doc/mise/LICENSE
    runHook postInstall
  '';

  meta = {
    description = "dev tools, env vars, task runner (prebuilt binary)";
    homepage = "https://github.com/jdx/mise";
    mainProgram = "mise";
  };
}
