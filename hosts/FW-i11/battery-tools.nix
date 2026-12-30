{ writeShellScriptBin }:

{
  power_now = writeShellScriptBin "power_now" ''
#!/usr/bin/env bash
          'cat' /sys/class/power_supply/BAT1/current_now /sys/class/power_supply/BAT1/voltage_now | xargs | awk '{printf "%.2f W", $1*$2/1e12}'
  '';

  charge_percentage = writeShellScriptBin "charge_percentage" ''
#!/usr/bin/env bash
          cat /sys/class/power_supply/BAT1/charge_now /sys/class/power_supply/BAT1/charge_full | xargs | awk '{printf "%.2f%%", ($1/$2)*100}'
  '';
}
