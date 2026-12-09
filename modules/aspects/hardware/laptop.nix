{
  den.aspects.hardware.laptop = {
    nixos = {lib, ...}: {
      networking.networkmanager.wifi = {
        powersave = true;
        macAddress = "preserve";
      };

      powerManagement.cpuFreqGovernor = lib.mkDefault "powersave";

      services = {
        thermald.enable = true;
        power-profiles-daemon.enable = true;
        logind.settings.Login = {
          HandleLidSwitch = lib.mkDefault "suspend";
          HandleLidSwitchExternalPower = "ignore";
          HandleLidSwitchDocked = "ignore";
          HandlePowerKey = lib.mkDefault "suspend";
          HandleSuspendKey = "suspend";
          HandleHibernateKey = "suspend";
          PowerKeyIgnoreInhibited = "yes";
          SuspendKeyIgnoreInhibited = "yes";
          HibernateKeyIgnoreInhibited = "yes";
        };
        upower = {
          enable = true;
          usePercentageForPolicy = true;
          allowRiskyCriticalPowerAction = false;
          percentageLow = 20;
          percentageCritical = 10;
          percentageAction = 5;
          timeLow = 1200;
          timeCritical = 300;
          timeAction = 120;
          criticalPowerAction = "HybridSleep";
        };
      };
    };
  };
}
