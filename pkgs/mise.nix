{ pkgs }:
let
  version = "2026.12.7";

  # nixpkgs の mise は Rust ソースからビルドされてしまうため、
  # GitHub Releases のビルド済みバイナリを取得してビルドを回避する。
  plat =
    {
      aarch64-darwin = {
        asset = "macos-arm64";
        sha256 = "7cbd0558282ef21460144b5e0f12a4b2fdcf2bc86b958dd81f7f2a21e6db6a8c";
      };
      x86_64-darwin = {
        asset = "macos-x64";
        sha256 = "1adccb65a30d4c785b14ac3038ba1dc1d1ede718e7942a2e396d6829429350f1";
      };
      aarch64-linux = {
        asset = "linux-arm64";
        sha256 = "98442d0a565fbd25a8e1393e9a830c8f118215210713065668109bada9e507a4";
      };
      x86_64-linux = {
        asset = "linux-x64";
        sha256 = "a2d323c21b4e5386fe556aef130f2268620ad0a2fc4c7aff664e4275868a749f";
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
