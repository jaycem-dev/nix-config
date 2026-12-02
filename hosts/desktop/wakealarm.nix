{ pkgs, ... }:
let
  wakeTime = "10:00";
  suspendTime = "02:00";
in
{
  systemd.services.arm-rtc-wakealarm = {
    description = "Arm RTC wake alarm for ${wakeTime}";
    before = [ "sleep.target" ];
    wantedBy = [ "sleep.target" ];
    path = [ pkgs.util-linux ]; # for rtcwake; date comes from systemd.defaultPath
    serviceConfig.Type = "oneshot";

    script = ''
      target=$(date -d "today ${wakeTime}" +%s)
      if [ "$target" -le "$(date +%s)" ]; then
        target=$(date -d "tomorrow ${wakeTime}" +%s)
      fi

      echo 0 > /sys/class/rtc/rtc0/wakealarm || true
      rtcwake -m no -t "$target"
      echo "RTC wake alarm set for $(date -d "@$target")"
    '';
  };

  systemd.services.auto-suspend = {
    description = "Automatic suspend at ${suspendTime}";
    path = [ pkgs.systemd ];

    serviceConfig.Type = "oneshot";
    script = ''
      now=$(date +%s)
      scheduled=$(date -d "today ${suspendTime}" +%s)

      # Timers missed while suspended fire on resume (e.g. at the ${wakeTime}
      # wake), so only suspend close to ${suspendTime}.
      if [ "$now" -lt "$scheduled" ] || [ $((now - scheduled)) -gt 600 ]; then
        echo "Not suspending: it is $(date +%H:%M), scheduled for ${suspendTime}"
        exit 0
      fi

      systemctl suspend
    '';
  };

  systemd.timers.auto-suspend = {
    wantedBy = [ "timers.target" ];
    timerConfig.OnCalendar = suspendTime;
  };
}
