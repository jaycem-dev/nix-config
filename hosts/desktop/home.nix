{
  imports = [ ../../home ];

  xdg.configFile."rex/hosts.lua".source = ./rex-hosts.lua;

  userSettings = {
    theme = {
      name = "vesper";
      # opacity = 0.9;
      # borderRadius = 10;
    };
  };
}
