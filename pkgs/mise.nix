{ pkgs }:
let
  version = "2026.12.14";

  # nixpkgs の mise は Rust ソースからビルドされてしまうため、
  # GitHub Releases のビルド済みバイナリを取得してビルドを回避する。
  plat =
    {
      aarch64-darwin = {
        asset = "macos-arm64";
        sha256 = "57ee48b83441b48cecab84b88037f114621befa97ec0b67eba05d10a63155548";
      };
      x86_64-darwin = {
        asset = "macos-x64";
        sha256 = "14556265f847538d9a0a5a3c40fc2f70e7802a94ce2e69fa3bee7bfaf11d2afd";
      };
      aarch64-linux = {
        asset = "linux-arm64";
        sha256 = "c89d1af453f34a5042d274ea84bba4a4ac31f26ef129f1c7ce0a0d86dbb1e648";
      };
      x86_64-linux = {
        asset = "linux-x64";
        sha256 = "96d3df4db1da424866732d9b0c1b7341b9ecc7b8e683268b301369e7bd8321a3";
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
