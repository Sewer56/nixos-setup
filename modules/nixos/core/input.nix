{config, ...}: {
  # Configure keymap in X11
  services.xserver.xkb = {
    layout = "us";
    variant = "";
  };

  # Configure console keymap
  console.keyMap = "us";

  # Mouse Emulation for BTD6
  programs.ydotool.enable = true;
  users.users.sewer.extraGroups = [config.programs.ydotool.group];
}
