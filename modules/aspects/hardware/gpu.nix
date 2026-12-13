{den, ...}: {
  den.aspects.hardware.gpu = {
    graphics = {
      nixos = {
        lib,
        pkgs,
        host,
        ...
      }: {
        hardware.graphics = {
          enable = true;
          enable32Bit = true;
        };

        environment.systemPackages = [
          pkgs.pciutils
          pkgs.mesa-demos
          pkgs.libva-utils
          pkgs.vulkan-tools
          pkgs.vulkan-loader
          pkgs.vulkan-extension-layer
          pkgs.vulkan-validation-layers
        ];

        users.groups = let
          userNames = host.users |> lib.mapAttrsToList (_: u: u.userName);
        in {
          kvm.members = userNames;
          video.members = userNames;
          render.members = userNames;
        };
      };
    };

    amd = {
      includes = [den.aspects.hardware.gpu.graphics];
      nixos = {pkgs, ...}: {
        boot = {
          kernelModules = [
            "amdgpu"
            "radeon"
          ];
          kernelParams = [
            "amdgpu.runpm=0"
            "amdgpu.abmlevel=0"
            "amdgpu.gpu_recovery=1"
            "amdgpu.ppfeaturemask=0xffffffff"
            "amdgpu.lockup_timeout=10000"
            "radeon.modeset=0"
          ];
        };

        services.xserver.videoDrivers = ["amdgpu"];

        hardware = {
          amdgpu = {
            initrd.enable = true;
            opencl.enable = true;
            overdrive.enable = true;
          };
          graphics.extraPackages = [
            pkgs.libva
            pkgs.libva-vdpau-driver
            pkgs.libvdpau-va-gl
          ];
        };

        environment.systemPackages = [
          pkgs.nvtopPackages.amd
          pkgs.clinfo
        ];
      };
    };

    intel = {
      includes = [den.aspects.hardware.gpu.graphics];
      nixos = {pkgs, ...}: {
        boot = {
          kernelModules = ["i915"];
          kernelParams = [
            "i915.enable_guc=3"
            "i915.enable_dc=4"
            "i915.fastboot=1"
          ];
        };

        services.xserver.videoDrivers = ["modesetting"];

        hardware.graphics.extraPackages = [
          pkgs.intel-media-driver
          pkgs.intel-ocl
          pkgs.vpl-gpu-rt
          pkgs.intel-compute-runtime
          pkgs.intel-vaapi-driver
          pkgs.libvdpau-va-gl
        ];

        environment = {
          systemPackages = [
            pkgs.intel-gpu-tools
            pkgs.nvtopPackages.intel
          ];
          sessionVariables = {
            VDPAU_DRIVER = "va_gl";
            LIBVA_DRIVER_NAME = "iHD";
            LIBVA_DRIVERS_PATH = "${pkgs.intel-media-driver}/lib/dri";
          };
        };
      };
    };
  };
}
