{ config, pkgs, ... }:

{
  # Ativa o driver proprietário NVIDIA.
  services.xserver.videoDrivers = [ "nvidia" ];

  hardware.nvidia = {
    # Usa a versão estável compatível com o kernel selecionado.
    package = config.boot.kernelPackages.nvidiaPackages.stable;

    # DRM Kernel Mode Setting é recomendado para Wayland/Hyprland.
    modesetting.enable = true;

    # Gerenciamento de energia da GPU.
    powerManagement.enable = true;

    # Usa o módulo proprietário, não o módulo NVIDIA aberto.
    open = false;
  };

  # Firmware redistribuível exigido por parte do hardware NVIDIA.
  hardware.enableRedistributableFirmware = true;

  # Ativa o suporte a Ollama 
  services.ollama = {
    enable = false;
    package = pkgs.ollama-cuda;
  };

  nix.settings = {
    extra-substituters = [
      "https://cache.nixos-cuda.org"
    ];

    extra-trusted-public-keys = [
      "cache.nixos-cuda.org:74DUi4Ye579gUqzH4ziL9IyiJBlDpMRn9MBN8oNan9M="
    ];
  };
  
}
