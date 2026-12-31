_: {
  flake.nixOSModules.strata = {lib, ...}: {
    # Podman runs the Strata server as a system container. The NVIDIA
    # Container Toolkit generates the CDI spec that passes the GPU into it
    # via `--device nvidia.com/gpu=all`.
    virtualisation = {
      podman.enable = lib.mkForce false;

      oci-containers = {
        backend = "podman";
        containers.strata = {
          # Pinned release; bump the tag to update the engine (the model and
          # presets live in the `strata-data` volume and survive updates).
          image = "ghcr.io/niko1221/strata:0.2.47-cuda13";
          autoStart = true;

          # Reachable on the LAN and the NetBird overlay; the container always
          # requires the API key for /v1 requests.
          ports = ["0.0.0.0:8080:8080"];

          volumes = ["strata-data:/data"];
          devices = ["nvidia.com/gpu=all"];

          environment = {
            # Qwen4-35B-A3B, default Compact build (fits a 12 GiB+ card; spills
            # experts to RAM on smaller cards). Swap to Balanced (24 GiB) or
            # Ultra (32 GiB) if the GPU has the VRAM.
            FAMILY = "qwen4-35b-a3b";
            MODEL = "Compact";
          };

          extraOptions = [
            # Let the engine pin the RAM it loads the model into.
            "--ulimit"
            "memlock=-1:-1"
            "--shm-size"
            "2g"
            # Give the model time to unload cleanly on stop.
            "--stop-timeout"
            "120"
          ];
        };
      };
    };

    hardware.nvidia-container-toolkit.enable = true;

    # The CDI spec must exist before the container starts, and systemd needs
    # to wait longer than Podman's 120s stop timeout.
    systemd.services.podman-strata = {
      after = ["nvidia-container-toolkit-cdi-generator.service"];
      requires = ["nvidia-container-toolkit-cdi-generator.service"];
      serviceConfig.TimeoutStopSec = lib.mkForce 180;
    };
  };
}
