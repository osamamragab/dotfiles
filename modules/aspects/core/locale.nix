{lib, ...}: {
  den.aspects.core.locale = {
    settings = {
      location = lib.mkOption {
        type = lib.types.str;
        default = "Cairo, Egypt";
        description = "Physical location of the host in `City, Country` format";
      };
      timeZone = lib.mkOption {
        type = lib.types.str;
        default = "Africa/Cairo";
        description = "IANA time zone identifier for the host";
      };
    };
    nixos = {
      lib,
      host,
      ...
    }: {
      time.timeZone = host.settings.core.locale.timeZone;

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
