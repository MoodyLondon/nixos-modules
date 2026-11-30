# Out-of-tree kernel modules for the Apple iBridge T1 chip:
# apple_ibridge and apple_ib_tb (Touch Bar).
{
  lib,
  stdenv,
  fetchFromGitHub,
  kernel,
}:

stdenv.mkDerivation {
  pname = "apple-ib-drv";
  version = "0-unstable-2019-08-31";

  # Head of the mbp15 branch.
  src = fetchFromGitHub {
    owner = "roadrunner2";
    repo = "macbook12-spi-driver";
    rev = "90cea3e8e32db60147df8d39836bd1d2a5161871";
    hash = "sha256-m2oBdK2SjjihCCYGHV4ce/57qkvVuZKQeL78VdbBEvA=";
  };

  patches = [ ./apple-ib-tb-k612.patch ];

  # Kernel 6.x API changes:
  # 1. report_fixup return type changed to const u8 *
  # 2. acpi_driver.owner field removed
  # 3. acpi_driver.ops.remove return type changed to void
  postPatch = ''
    sed -i 's/static __u8 \*appleib_report_fixup/static const __u8 *appleib_report_fixup/' apple-ibridge.c
    sed -i '/\.owner[[:space:]]*=[[:space:]]*THIS_MODULE/d' apple-ibridge.c
    sed -i 's/static int appleib_remove(/static void appleib_remove(/' apple-ibridge.c
    sed -i '/^static void appleib_remove/,/^}/s/return 0;//' apple-ibridge.c
    sed -i '/apple-ib-als/d' Makefile
  '';

  nativeBuildInputs = kernel.moduleBuildDependencies;

  makeFlags = [
    "KDIR=${kernel.dev}/lib/modules/${kernel.modDirVersion}/build"
  ];

  installPhase = ''
    install -D -m 444 -t $out/lib/modules/${kernel.modDirVersion}/kernel/drivers/misc \
      *.ko
  '';

  meta = {
    description = "Apple iBridge and Touch Bar kernel drivers";
    license = lib.licenses.gpl2Only;
    platforms = [ "x86_64-linux" ];
  };
}
