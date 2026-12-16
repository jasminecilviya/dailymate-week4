{
  description = "DailyMate — a calm daily task planner built with Flutter";

  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";

  outputs =
    { self, nixpkgs }:
    let
      systems = [
        "x86_64-linux"
        "aarch64-linux"
        "x86_64-darwin"
        "aarch64-darwin"
      ];
      forAllSystems = f: nixpkgs.lib.genAttrs systems (system: f nixpkgs.legacyPackages.${system});
    in
    {
      devShells = forAllSystems (pkgs: {
        default = pkgs.mkShell {
          name = "dailymate";
          packages = [
            # Same Flutter line the GitHub Actions workflow pins.
            pkgs.flutter
            pkgs.jdk21
            pkgs.git
            pkgs.android-tools
          ];
          shellHook = ''
            export JAVA_HOME="${pkgs.jdk21.home}"
            echo "DailyMate dev shell"
            echo "  flutter test      run the unit and widget tests"
            echo "  flutter build web build the browser preview"
            echo "  flutter build apk --release   needs ANDROID_SDK_ROOT or an SDK in ~/Android/Sdk"
          '';
        };
      });
    };
}
