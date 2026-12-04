{ nixos-hardware, pkgs, inputs, ... }:

{
  imports = [
    # Arquivo gerado por `nixos-generate-config` para discos e filesystems.
    # Copie-o para a raiz antes da primeira instalação.
    ./hardware-configuration.nix

    ./modules/boot.nix
    ./modules/hardware.nix
    ./modules/connections.nix
    ./modules/desktop.nix
    ./modules/users.nix
    ./modules/packages.nix
    ./modules/audio.nix
    ./modules/fonts.nix
    ./modules/qt-modules.nix

    # Tema do SDDM
    inputs.silentSDDM.nixosModules.default

    # Driver NVIDIA ativo neste perfil. Comente esta linha em máquinas sem NVIDIA.
    ./modules/nvidia.nix

    # Perfil oficial do ThinkPad T495.
    # nixos-hardware.nixosModules.lenovo-thinkpad-t495
  ];

  nixpkgs.config.allowUnfree = true;

  nix.settings.experimental-features = [ "nix-command" "flakes" ];

  time.timeZone = "America/Sao_Paulo";

  boot.kernelPackages = pkgs.linuxPackages_latest;

  nix.gc = {
    automatic = true;
    dates = "weekly";
    options = "--delete-older-than 7d";
  };

  services.xserver.xkb = {
    layout = "us";
    variant = "intl";
  };
  
  i18n.defaultLocale = "pt_BR.UTF-8";

  i18n.extraLocaleSettings = {
    LC_ADDRESS = "pt_BR.UTF-8";
    LC_IDENTIFICATION = "pt_BR.UTF-8";
    LC_MEASUREMENT = "pt_BR.UTF-8";
    LC_MONETARY = "pt_BR.UTF-8";
    LC_NAME = "pt_BR.UTF-8";
    LC_NUMERIC = "pt_BR.UTF-8";
    LC_PAPER = "pt_BR.UTF-8";
    LC_TELEPHONE = "pt_BR.UTF-8";
    LC_TIME = "pt_BR.UTF-8";
  };

  services.openssh = {
    enable = true;
    settings = {
      PermitRootLogin = "no";
      PasswordAuthentication = true;
    };
  };

  systemd.services.disable-acpi-wakeup = {
    description = "Disable spurious ACPI wakeup source (Kingston NVMe on GPP0)";
    wantedBy = [ "multi-user.target" ];
    serviceConfig = {
      Type = "oneshot";
      # Keep the unit active after it runs so a rebuild does not start it again.
      RemainAfterExit = true;
    };
    script = ''
      # /proc/acpi/wakeup is a toggle: writing GPP0 twice enables it again.
      # Change it only when the firmware reports it as enabled.
      if ${pkgs.gnugrep}/bin/grep -Eq '^GPP0[[:space:]].*enabled' /proc/acpi/wakeup; then
        echo GPP0 > /proc/acpi/wakeup
      fi
    '';
  };


  nixpkgs.overlays = [
    (final: prev: {
      discord = prev.discord.override {
        unwrappedDiscord =
          prev.discord.passthru.unwrappedDiscord.overrideAttrs (old: {
            nativeBuildInputs =
              (old.nativeBuildInputs or [ ]) ++ [ final.jq ];

            postInstall = (old.postInstall or "") + ''
              build_info="$out/opt/Discord/resources/build_info.json"

              ${final.jq}/bin/jq \
                --arg modules "$out/opt/Discord/modules" \
                '.newUpdater = false | .localModulesRoot = $modules' \
                "$build_info" > "$build_info.tmp"

              mv "$build_info.tmp" "$build_info"
            '';
          });
      };
    })
  ];

  
  system.stateVersion = "26.05";
}
