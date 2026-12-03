{
  config,
  pkgs,
  osConfig,
  ...
}:

let
  isNvidiaSystem = osConfig.hardware.nvidia.modesetting.enable or false;
  obs-intel = pkgs.symlinkJoin {
    name = "obs-studio-intel";
    paths = [ pkgs.obs-studio ];
    nativeBuildInputs = [ pkgs.makeWrapper ];
    postBuild = ''
      wrapProgram $out/bin/obs \
        --set __NV_PRIME_RENDER_OFFLOAD 0 \
        --set __GLX_VENDOR_LIBRARY_NAME mesa \
        --set DRI_PRIME 0
    '';
  };
in
{
  programs.obs-studio = {
    enable = true;
    package = if isNvidiaSystem then obs-intel else pkgs.obs-studio;
  };

  # programs.niri.settings.binds = with config.lib.niri.actions; {
  #   "Mod+Shift+O".action.spawn = "obs";
  # };
}
