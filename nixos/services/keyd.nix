{ pkgs, ... }: {
  services.keyd = {
    enable = true;
    # remaps are based on colemak-dh,
    # but the config is on qwerty so some combos won't make much sense
    keyboards.default.settings = {
      main = {
        a = "overloadt(shift, a, 180)";
        s = "overloadt(meta, s, 180)";
        d = "overloadt(alt, d, 180)";
        f = "overloadt(control, f, 180)";
        c = "overloadt(meta, c, 180)";
        g = "overloadt(altgr, g, 180)";
        m = "overloadt(meta, m, 180)";
        j = "overloadt(control, j, 180)";
        k = "overloadt(alt, k, 180)";
        l = "overloadt(meta, l, 180)";
        ";" = "overloadt(shift, ;, 180)";

        # Chords
        "w+e" = "backspace";
        "i+o" = "enter";

        space = "overloadt(extend, space, 180)";
      };

      extend = {
        # q = "";
        # w = "";
        # e = "";
        # r = "";
        # t = "";
        # y = "";
        # u = "";
        i = "up";
        # o = "";
        # p = "";

        a = "shift";
        s = "meta";
        d = "alt";
        f = "control";
        g = "altgr";
        h = "backspace";
        j = "left";
        k = "down";
        l = "right";
        ";" = "enter";

        "102nd" = "brightnessdown";
        z = "brightnessup";
        x = "volumedown";
        c = "volumeup";
        v = "mute";
        n = "micmute";
        m = "previoussong";
        comma = "playpause";
        dot = "nextsong";
      };
    };
  };

  environment.etc."libinput/local-overrides.quirks".text = pkgs.lib.mkForce ''
    [Serial Keyboards]

    MatchUdevType=keyboard
    MatchName=keyd*keyboard
    AttrKeyboardIntegration=internal
  '';
}
