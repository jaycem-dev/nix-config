{ osConfig, ... }:
{
    # Keep notification backgrounds opaque until Mako supports ext-background-effect-v1.
    # https://github.com/emersion/mako/issues/631
    stylix.targets.mako.opacity.override.popups = 1.0;

    services.mako = {
        enable = true;

        settings = {
            width = 400;
            padding = 10;
            margin = 15;
            border-size = 2;
            border-radius = osConfig.customSettings.theme.borderRadius;
            layer = "overlay";

            "category=osd" = {
                anchor = "top-center";
                padding = 5;
                width = 200;
                height = 50;
                default-timeout = 1500;
                history = false;
            };
        };
    };
}
