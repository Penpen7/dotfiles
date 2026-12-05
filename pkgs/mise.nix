{ pkgs }:
let
  version = "2026.12.3";

  # nixpkgs の mise は Rust ソースからビルドされてしまうため、
  # GitHub Releases のビルド済みバイナリを取得してビルドを回避する。
  plat =
    {
      aarch64-darwin = {
        asset = "macos-arm64";
        sha256 = "133fb88f530eb3a3e2a7637f5a568c7ea5b683c7a49f391be39fcb8f4b3e98c7";
      };
      x86_64-darwin = {
        asset = "macos-x64";
        sha256 = "cc9e11554fc3ea92e6613087759d96eb34220868df14121784d8ae2018e000c4";
      };
      aarch64-linux = {
        asset = "linux-arm64";
        sha256 = "a6233fc2a0bec749f10c578c565c1c5a6418b34e905724b671288f69ab3dd21d";
      };
      x86_64-linux = {
        asset = "linux-x64";
        sha256 = "6bf81f3b5697e84af967aa94ebce9cc848ef5f1975216f19c1f211c6f476a172";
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
