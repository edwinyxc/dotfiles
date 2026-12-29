{ ... }:
{
  programs.firefox = {
    enable = true;
    autoConfig = ''
      pref("browser.taskbarTabs.enabled", true);
      pref("browser.compactmode.show", true);

      // Input distance, in percent. GTK touchpad pans also use X and Y.
      // Disable the optional line-wheel boost. The previous factors of 50 were ignored.
      pref("mousewheel.system_scroll_override.enabled", false);
      pref("mousewheel.default.delta_multiplier_x", 35);
      pref("mousewheel.default.delta_multiplier_y", 35);
      pref("mousewheel.default.delta_multiplier_z", 35);

      // Smooth wheel and keyboard motion. Lower spring constants respond more gently.
      // First event or gap >= 12 ms: 200. Shorter gaps: 250.
      // Firefox 162 checks this split before slowdown (default minimum 12 ms),
      // so no separate slowdown phase or Bezier weights are needed here.
      pref("general.smoothScroll.msdPhysics.enabled", true);
      pref("general.smoothScroll.msdPhysics.continuousMotionMaxDeltaMS", 12);
      pref("general.smoothScroll.msdPhysics.motionBeginSpringConstant", 200);
      pref("general.smoothScroll.msdPhysics.regularSpringConstant", 250);
    '';
  };

  environment.sessionVariables.MOZ_USE_XINPUT2 = "1";
}
