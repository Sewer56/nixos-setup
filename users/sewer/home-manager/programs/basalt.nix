# Runs Basalt locally on the desktop.
#
# Run `basalt start` to download missing models and remove unlisted ones.
# At login, the server starts only if all configured models are already on disk.
#
# Models are unloaded if >10 minutes idle.
{
  lib,
  pkgs,
  hostOptions,
  ...
}: let
  # The first model is served.
  # Remainder are kept on disk.
  models = [
    {
      repo = "ukisai/Swift-Qwen4-35B-A3B-Basalt";
      file = "Swift-Qwen4-35B-A3B-NVFP4.basalt";
      alias = "Qwen4-35B-A3B";
    }
  ];

  model = builtins.head models;
  modelDir = ".local/share/basalt/managed-models";
  modelFiles = map (m: "${modelDir}/${m.file}") models;
  port = "18987";

  # Python dependencies for the Basalt server.
  python = pkgs.python3.withPackages (ps:
    with ps; [
      numpy
      jinja2
      markupsafe
      regex
      pyyaml
      tqdm
      pillow
      pypdf
      psutil
    ]);

  # Package Basalt with the CUDA libraries it needs.
  runtime = pkgs.stdenv.mkDerivation rec {
    pname = "basalt-llm";
    version = "0.7.3";

    src = pkgs.fetchurl {
      url = "https://github.com/jesdga95/basalt/releases/download/v${version}/basalt-v${version}-linux-x64.tar.gz";
      sha256 = "800395a6520157e02096d9397548e8da0f492077e13b4c8fbc409659132852a3";
    };

    nativeBuildInputs = [pkgs.autoPatchelfHook];
    buildInputs = [pkgs.stdenv.cc.cc.lib pkgs.cudaPackages.cuda_cudart pkgs.cudaPackages.libcublas];
    runtimeDependencies = [pkgs.cudaPackages.cuda_nvrtc.lib];

    installPhase = ''
      mkdir -p "$out"
      cp -r bin data serve tools LICENSE THIRD_PARTY_LICENSES "$out/"
    '';
  };

  setup = pkgs.writeShellApplication {
    name = "basalt-setup";
    runtimeInputs = [pkgs.coreutils pkgs.huggingface-cli];
    text = ''
      dir="$HOME/${modelDir}"
      mkdir -p "$dir"
      cd "$dir"

      # Download missing models from Hugging Face.
      ${lib.concatMapStringsSep "\n" (m: ''
          if [[ ! -f ${lib.escapeShellArg m.file} ]]; then
            hf download ${lib.escapeShellArgs [m.repo m.file]} --local-dir .
          fi
        '')
        models}

      # Remove models no longer listed in the configuration.
      shopt -s nullglob
      for file in *.basalt; do
        case "$file" in
          ${lib.concatMapStringsSep "|" (m: lib.escapeShellArg m.file) models}) continue ;;
        esac
        rm -- "$file"
      done
    '';
  };
in {
  config = lib.mkIf (!hostOptions.hardware.hasBattery) {
    # Control the service with the `basalt` command.
    home.packages = [
      (pkgs.writeShellApplication {
        name = "basalt";
        runtimeInputs = [pkgs.curl pkgs.systemd];
        text = ''
          unit=basalt-serve.service
          url=http://127.0.0.1:${port}
          usage="Usage: basalt [start|stop|restart|status|log]"

          case "''${1:-status}" in
            start|restart)
              if [[ $1 == start ]]; then
                ${lib.getExe setup}
              fi

              systemctl --user "$1" "$unit"

              curl -fs --retry 30 --retry-connrefused --retry-delay 1 --max-time 2 "$url/health" >/dev/null || {
                echo "Basalt did not respond. See: basalt log" >&2
                exit 1
              }
              echo "Basalt listening at $url. The first request loads the model."
              ;;
            stop) systemctl --user stop "$unit" ;;
            status) systemctl --user status "$unit" --no-pager ;;
            log) journalctl --user -u "$unit" -n 50 -f ;;
            -h|--help|help) echo "$usage" ;;
            *) echo "$usage" >&2; exit 2 ;;
          esac
        '';
      })
    ];

    systemd.user.services.basalt-serve = {
      Unit.Description = "Basalt LLM server (Swift-Qwen4-35B-A3B NVFP4, 256K context)";
      Unit.PartOf = ["graphical-session.target"];
      Unit.ConditionPathExists = map (file: "%h/${file}") modelFiles;
      Install.WantedBy = ["graphical-session.target"];

      Service = {
        Environment = "LD_LIBRARY_PATH=/run/opengl-driver/lib";

        ExecStart = lib.concatStringsSep " " [
          "${runtime}/bin/basalt serve %h/${modelDir}/${model.file} --alias ${model.alias}"
          "--python ${python}/bin/python --host 0.0.0.0 --port ${port}"
          "--kv int8 --max-context 262144 --ple-io direct --request-lines"
          "--lazy --idle-unload 600 --vision dynamic"
        ];
      };
    };
  };
}
