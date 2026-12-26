{ pkgs }:
let
  version = "2026.12.17";

  # nixpkgs の mise は Rust ソースからビルドされてしまうため、
  # GitHub Releases のビルド済みバイナリを取得してビルドを回避する。
  plat =
    {
      aarch64-darwin = {
        asset = "macos-arm64";
        sha256 = "724274b42e33c104086a3c8b887f2272e6ed2e0deff399b8dab142645e808e4b";
      };
      x86_64-darwin = {
        asset = "macos-x64";
        sha256 = "174bb2f94463dbd2513215d0792cc8e0df63c4e3c81c23c04f5bea011f81f080";
      };
      aarch64-linux = {
        asset = "linux-arm64";
        sha256 = "c7d8159bbfa8539d91153066784d19de8f7c204f870dd2ad11f1bb12590dfb6a";
      };
      x86_64-linux = {
        asset = "linux-x64";
        sha256 = "1329f4460fb0b3cb086a9ed41d638bc962061e2830371bbc2d3e2e9828c12da6";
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
