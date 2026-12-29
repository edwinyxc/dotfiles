{ config, pkgs, lib, ... }:
{

  programs.niri.enable = true;

  #programs.dankMaterialShell = {
  #  enable = true;

  #  systemd = {
  #    enable = true;
  #    restartIfChanged = true;
  #  };
  #};

  security.polkit.enable = true; # polkit
  services.gnome.gnome-keyring.enable = true; # secret service
  security.pam.services.swaylock = {};

  programs.waybar.enable = true; # top bar
  environment.systemPackages = with pkgs; [
    #alacritty
    fuzzel 
    #swaylock 
    #mako 
    #swayidle 
    waybar
    hardinfo2
    bluetui
    xwayland-satellite # xwayland support
  ];

  programs.nm-applet.enable = true; # top bar

  environment.sessionVariables.NIXOS_OZONE_WL = "1";
#  services = {
#    desktopManager.gnome.enable = true; # convenience
#    displayManager.gdm.enable = true;
#  };
  services.upower.enable = true;
  services.power-profiles-daemon.enable = true;


  # Waybar
  #
  #
  systemd.user.services.waybar = {
    path  = [
      pkgs.bash
      pkgs.gawk
      pkgs.coreutils
      pkgs.my-custom-scripts.power_now
    ];
  };

  environment.etc."xdg/waybar/config".text = ''
{
    "layer": "top",
    "position": "top",
    "height": 16,
    "spacing": 5,

    "modules-left": ["niri/workspaces",  "temperature"],
    "modules-center": ["clock", "idle_inhibitor"],
    "modules-right": ["wireplumber",  "custom/power_now", "backlight", "battery", "power-profiles-daemon", "network", "bluetooth", "tray"],

    "niri/workspaces": {
        "format": "<span size='larger'>{icon}</span>",
        "on-click": "activate",
        "format-icons": {
            "active": "\uf444",
            "default": "\uf4c3"
        },
        "icon-size": 10,
        "sort-by-number": true,
        "persistent-workspaces": {
            "1": [],
            "2": [],
            "3": [],
            "4": [],
            "5": []
        }
    },

    "clock": {
	"interval" : 60,
	"tooltip" : true,
	"format" : "{:%d-%m-%Y | %H:%M}",
	"timezone" : "Austrlia/Sydney",
	"tooltip-format" : " <tt><small>{calendar}</small></tt>",
	"calendar" : {
		"mode" : "month",
		"mode-mon-col" : 3
	}
    },

    "wireplumber": {
        "format": "\udb81\udd7e  {volume}%",
        "max-volume": 100,
        "scroll-step": 5
    },
    

    "backlight" : {
	    "format" : "{percent}% {icon}",
	    "format-icons":["","","","","","","","",""]
    },

    "battery": {
	"states" : {
		"good" : 85,
		"warning" : 30,
		"critical" : 15
	},
	"format" : "{capacity}% {icon}",
	"format-charging" : "{capacity}% ",
	"format-plugged" : "{capacity}% ",
	"format-icons" : [ "" ,"" ,"" ,"" ,"" ]
    },

    "memory": {
        "interval": 30,
        "format": "\uf4bc  {used:0.1f}G"
    },

    "temperature": {
        "format": "{temperatureC}°C"
    },

    "network": {
        "format": "",
        "format-ethernet": "\udb83\udc9d",
        "format-wifi": "{icon}",
        "format-disconnected": "\udb83\udc9c",
        "format-icons": ["\udb82\udd2f", "\udb82\udd1f", "\udb82\udd22", "\udb82\udd25", "\udb82\udd28"],
        "tooltip-format-wifi": "{essid} ({signalStrength}%) [{ifname}] {ipaddr}",
        "tooltip-format-ethernet": "{ifname}",
        "tooltip-format-disconnected": "Disconnected"
    },

    "bluetooth": {
        "format": "\udb80\udcaf",
        "format-disabled": "\udb80\udcb2",
        "format-connected": "\udb80\udcb1",
        "tooltip-format": "{controller_alias}\t{controller_address}",
        "tooltip-format-connected": "{controller_alias}\t{controller_address}\n\n{device_enumerate}",
        "tooltip-format-enumerate-connected": "{device_alias}\t{device_address}"
    },

    "hyprland/language": {
        "format": "{short}"
    },

    "tray": {
        "icon-size": 16,
        "spacing": 16
    },

    "custom/power_now": { 
	"exec": "power_now",
	"format":"{}",
	"interval":5
    },

    "power-profiles-daemon": {
	    "format": "{icon}",
	    "tooltip-format": "Power profile: {profile}\nDriver: {driver}",
	    "tooltip": true,
	    "format-icons": {
		    "default": "",
		    "performance": "",
		    "balanced": "",
		    "power-saver": ""
	    }
    },


    /*
    "custom/platform-profile": {
	"format": "{icon} ",
	"exec": "power_now",
	"return-type": "json",
	"restart-interval": 1,
	"format-icons": {
	    "quiet": "\udb80\udf2a",
	    "balanced": "\udb80\ude10",
	    "performance": "\uf427",
            "default": "?"
	}
    },
    */

    "idle_inhibitor": {
        "format": "{icon}",
        "format-icons": {
            "activated": "\udb80\udd76",
            "deactivated": "\udb83\udfaa"
        }
    }
}
  '';
  environment.etc."xdg/waybar/style.css".text = ''
* {
    border:        none;
    border-radius: 0;
    font-family:   Sans;
    font-size:     14px;
    box-shadow:    none;
    text-shadow:   none;
    transition-duration: 0s;
}

window {
    color:      rgba(217, 216, 216, 1);
    background: rgba(35, 31, 32, 0.00);
}

window#waybar.solo {
    color:      rgba(217, 216, 216, 1);
    background: rgba(35, 31, 32, 0.85);
}

#workspaces {
}

#workspaces button {
    padding:    0 5px;
    color:      rgba(217, 216, 216, 0.4);
}

#workspaces button.visible {
    color:      rgba(217, 216, 216, 1);
}

#workspaces button.focused {
    border-top: 3px solid rgba(217, 216, 216, 1);
    border-bottom: 3px solid rgba(217, 216, 216, 0);
}

#workspaces button.urgent {
    color:      rgba(238, 46, 36, 1);
}

#mode,#power-profiles-daemon, #bluetooth, #battery, #cpu, #memory, #network, #pulseaudio, #idle_inhibitor, #backlight, #custom-storage, #custom-spotify, #custom-weather, #custom-mail {
	padding:0 10px 0 0;
}

#power-profiles-daemon {
}

#battery {
}

#network {
}

#bluetooth {
}

#clock {
    margin:     0px 16px 0px 10px;
    min-width:  140px;
}

#battery.warning {
   color:       rgba(255, 210, 4, 1);
}

#battery.critical {
    color:      rgba(238, 46, 36, 1);
}

#battery.charging {
    color:      rgba(217, 216, 216, 1);
}

#custom-storage.warning {
    color:      rgba(255, 210, 4, 1);
}

#custom-storage.critical {
    color:      rgba(238, 46, 36, 1);
}
  '';
}
