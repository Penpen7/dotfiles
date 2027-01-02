{ pkgs }:
let
  version = "2027.1.0";

  # nixpkgs の mise は Rust ソースからビルドされてしまうため、
  # GitHub Releases のビルド済みバイナリを取得してビルドを回避する。
  plat =
    {
      aarch64-darwin = {
        asset = "macos-arm64";
        sha256 = "996b07bb8fb4da53005bd6b3a67d152a3c18710f1764703ff48a20e8c696adc1";
      };
      x86_64-darwin = {
        asset = "macos-x64";
        sha256 = "a88dfe290988c601a1f144c404247ff08ed43683c02f2ffd99f13a4e3c049103";
      };
      aarch64-linux = {
        asset = "linux-arm64";
        sha256 = "4ece3158f5ad341e860d5a648d3e7607cfa207d42d706ec3ee2644feb09040f8";
      };
      x86_64-linux = {
        asset = "linux-x64";
        sha256 = "6bf9fa7f2f934bd78e63845fe3c32b4b20537c19cd90a6c75fda265fa253dcd7";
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
