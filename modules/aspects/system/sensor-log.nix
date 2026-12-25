{
  den.aspects.sensor-log.nixos = {
    services.prometheus.exporters = {
      node = {
        enable = true;
        enabledCollectors = [ "drm" ];
      };
      smartctl.enable = true;
    };

    # Lets node_exporter read CPU power.
    systemd.services.prometheus-node-exporter.serviceConfig = {
      AmbientCapabilities = [ "CAP_DAC_READ_SEARCH" ];
      CapabilityBoundingSet = [ "CAP_DAC_READ_SEARCH" ];
    };
  };
}
