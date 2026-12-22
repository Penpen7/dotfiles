{ pkgs }:
let
  version = "2026.12.15";

  # nixpkgs の mise は Rust ソースからビルドされてしまうため、
  # GitHub Releases のビルド済みバイナリを取得してビルドを回避する。
  plat =
    {
      aarch64-darwin = {
        asset = "macos-arm64";
        sha256 = "faabf95980a7394b976e059c09f95d33cc25ea2f7f896950e3d80103bc8520e4";
      };
      x86_64-darwin = {
        asset = "macos-x64";
        sha256 = "c7a732edb8b0bf6756fb5f033e69dc14ae7d7274d1482c8666bdaaa8ad7e2813";
      };
      aarch64-linux = {
        asset = "linux-arm64";
        sha256 = "325f3dc74db7a37945af0468d0a37b08af5fa30f29c81b765c53e1d4e812488b";
      };
      x86_64-linux = {
        asset = "linux-x64";
        sha256 = "9dc994017cf6af3c8f73cd9ab06539bc76282561259d6b34af4577e36a08eaec";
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
