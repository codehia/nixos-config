{
  den.aspects.graphics = {
    nixos.hardware = {
      graphics = {
        enable = true;
      };
      amdgpu.initrd.enable = true;
    };
  };
}
