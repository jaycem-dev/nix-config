{
  programs.hyprlock = {
    enable = true;
    settings = {
      auth = {
        "fingerprint:enabled" = true;
        "fingerprint:ready_message" = "Scan fingerprint to unlock";
        "fingerprint:present_message" = "Scanning fingerprint…";
      };

      label = [
        {
          text = "<b>$TIME</b>";
          font_size = 96;
          position = "0, 8%";
        }
        {
          text = "$FPRINTPROMPT";
          font_size = 16;
          position = "0, -15%";
        }
      ];

      input-field = {
        position = "0, -8%";
        fade_on_empty = false;
      };
    };
  };
}
