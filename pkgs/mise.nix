{ pkgs }:
let
  version = "2026.12.18";

  # nixpkgs の mise は Rust ソースからビルドされてしまうため、
  # GitHub Releases のビルド済みバイナリを取得してビルドを回避する。
  plat =
    {
      aarch64-darwin = {
        asset = "macos-arm64";
        sha256 = "f150c7a0dd4ae3fe45515fc341afba7bd783990e71a72323e80db7bd8e481e33";
      };
      x86_64-darwin = {
        asset = "macos-x64";
        sha256 = "8b42466f4f88d24d49d4c6c507f91232ed595aea42022d481f0430183cceb382";
      };
      aarch64-linux = {
        asset = "linux-arm64";
        sha256 = "b5879cc14029d1841f5ef1123052fb4ab1ac0feb720ed1a7e4fd034553963e63";
      };
      x86_64-linux = {
        asset = "linux-x64";
        sha256 = "242c1857896a8784cc23591a21edbd31cfe868e362946e01e5afee5106bb7b23";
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
