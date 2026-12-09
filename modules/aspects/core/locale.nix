{
  den.aspects.core.locale = {
    nixos = {lib, ...}: {
      time.timeZone = lib.mkDefault "Africa/Cairo";

      i18n = {
        defaultLocale = "en_US.UTF-8";
        extraLocaleSettings = {
          LANGUAGE = "en_US:en";
          LC_TIME = "C.UTF-8";
          LC_NAME = "C.UTF-8";
          LC_PAPER = "C.UTF-8";
          LC_COLLATE = "C.UTF-8";
          LC_NUMERIC = "C.UTF-8";
          LC_ADDRESS = "C.UTF-8";
          LC_MONETARY = "C.UTF-8";
          LC_TELEPHONE = "C.UTF-8";
          LC_MEASUREMENT = "C.UTF-8";
          LC_IDENTIFICATION = "C.UTF-8";
        };
      };

      console = {
        keyMap = "us";
        font = lib.mkDefault "Lat2-Terminus16";
      };
    };
  };
}
