{
  description = "toasty: the toasty.sh command-line client";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    flake-utils.url = "github:numtide/flake-utils";
  };

  outputs =
    {
      self,
      nixpkgs,
      flake-utils,
    }:
    flake-utils.lib.eachDefaultSystem (
      system:
      let
        pkgs = import nixpkgs { inherit system; };
        package = pkgs.buildGo126Module {
          pname = "toasty-cli";
          version = builtins.head (
            builtins.match ".*var Version = \"([^\"]+)\".*" (builtins.readFile ./internal/cli/version.go)
          );
          src = self;
          vendorHash = "sha256-/mTZkvmdSfFR+tBxuUKdDVqpxVAU7vxtcBS2yz2WBjI=";
          subPackages = [ "cmd/toasty" ];
          env.CGO_ENABLED = 0;
          ldflags = [
            "-s"
            "-w"
          ];
          nativeCheckInputs = [
            pkgs.git
            pkgs.python3
          ];
          checkPhase = ''
            runHook preCheck
            export TOASTY_TEST_GO_BINARY="$GOPATH/bin/toasty"
            go test ./... -count=1
            runHook postCheck
          '';
          # tsy is a short alias for the same program.
          postInstall = ''
            ln -s toasty "$out/bin/tsy"
          '';
          meta = {
            description = "Human-facing CLI for toasty.sh";
            homepage = "https://toasty.sh";
            license = with pkgs.lib.licenses; [
              mit
              asl20
            ];
            mainProgram = "toasty";
            platforms = pkgs.lib.platforms.unix;
          };
        };
      in
      {
        packages = {
          toasty = package;
          default = package;
        };

        apps = {
          toasty = {
            type = "app";
            program = pkgs.lib.getExe package;
          };
          default = {
            type = "app";
            program = pkgs.lib.getExe package;
          };
        };

        devShells.default = pkgs.mkShell {
          packages = [
            pkgs.go_1_26
            pkgs.git
            pkgs.nodejs_24
            pkgs.shellcheck
          ];
        };
      }
    );
}
