# Compressed swap in RAM using lz4. On every host (base-system).
{
  den.aspects.zram = {
    nixos.zramSwap = {
      enable = true;
      priority = 100;
      algorithm = "lz4";
      memoryPercent = 50;
    };
  };
}
