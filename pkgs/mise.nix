{ pkgs }:
let
  version = "2026.12.11";

  # nixpkgs の mise は Rust ソースからビルドされてしまうため、
  # GitHub Releases のビルド済みバイナリを取得してビルドを回避する。
  plat =
    {
      aarch64-darwin = {
        asset = "macos-arm64";
        sha256 = "b3fc7c3d638c57dbf6890080f8e1369818eea3487bf82d2df6324cdeadb2d6b2";
      };
      x86_64-darwin = {
        asset = "macos-x64";
        sha256 = "cb4ffbbbfd194cf207640b04292619adc07239d4d72925de33be34322e487b12";
      };
      aarch64-linux = {
        asset = "linux-arm64";
        sha256 = "18223fcfbae4602e8c3a79c15a35fbe45d289a5fb6a931406b95930b9715f231";
      };
      x86_64-linux = {
        asset = "linux-x64";
        sha256 = "d3e04d6c7681f02447d917a2a008b323c0d4aaee9997d2549e49820bd05d229f";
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
