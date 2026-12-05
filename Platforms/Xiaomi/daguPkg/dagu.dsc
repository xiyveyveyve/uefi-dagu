## @file
# Xiaomi Mi 10 (dagu), SM8250: temporary UEFI menu bring-up.
# SPDX-License-Identifier: BSD-2-Clause-Patent
##

[Defines]
  PLATFORM_NAME                  = dagu
  PLATFORM_GUID                  = 0AA866E8-88D2-4CCD-910E-E43689D65E5B
  PLATFORM_VERSION               = 0.1
  DSC_SPECIFICATION              = 0x00010005
  OUTPUT_DIRECTORY               = Build/daguPkg
  SUPPORTED_ARCHITECTURES        = AARCH64
  BUILD_TARGETS                  = DEBUG
  SKUID_IDENTIFIER               = DEFAULT
  FLASH_DEFINITION               = daguPkg/dagu.fdf
  USE_CUSTOM_DISPLAY_DRIVER = 1
  SOC_TYPE                       = 2

!include KonaPkg/KonaPkg.dsc.inc

[BuildOptions]
  # The port must not draw through a guessed SEC framebuffer. SEC.c consumes
  # this opt-out; the unmodified stock DisplayDxe publishes the real GOP.
  *_CLANGPDB_AARCH64_CC_FLAGS = -D __KEEP_DAGU_SKIP__=1 -D UNIXNU_BRINGUP_MENU=1

[PcdsFixedAtBuild]
  gArmTokenSpaceGuid.PcdSystemMemoryBase|0x80000000
  gArmPlatformTokenSpaceGuid.PcdCPUCoresStackBase|0x9FF90000
  gArmPlatformTokenSpaceGuid.PcdCPUCorePrimaryStackSize|0x40000

  gSiliciumPkgTokenSpaceGuid.PcdSmbiosSystemManufacturer|"Xiaomi"
  gSiliciumPkgTokenSpaceGuid.PcdSmbiosSystemModel|"Pad 5 Pro 12.4"
  gSiliciumPkgTokenSpaceGuid.PcdSmbiosSystemRetailModel|"dagu"
  gSiliciumPkgTokenSpaceGuid.PcdSmbiosSystemRetailSku|"22081281AC"
  gSiliciumPkgTokenSpaceGuid.PcdSmbiosSystemBoardModel|"dagu"
  gSiliciumPkgTokenSpaceGuid.PcdFrameBufferWidth|1600
  gSiliciumPkgTokenSpaceGuid.PcdFrameBufferHeight|2560
  gSiliciumPkgTokenSpaceGuid.PcdFrameBufferColorDepth|32
  gQcomPkgTokenSpaceGuid.PcdPlatformType|"LA"

  # UniXNUDxe writes standard boot variables. Keep their backend in RAM.
  gEfiMdeModulePkgTokenSpaceGuid.PcdEmuVariableNvModeEnable|TRUE
  gEfiMdeModulePkgTokenSpaceGuid.PcdResetOnMemoryTypeInformationChange|FALSE
  gEfiMdeModulePkgTokenSpaceGuid.PcdCapsuleInRamSupport|FALSE
  gUniXNUPkgTokenSpaceGuid.PcdUniXNUDebugLevel|0x80000000
  # The platform default (0x8007EE0F) drops DEBUG_INFO and DEBUG_LOAD, which is
  # most of what a bring-up needs and also the first thing that ever calls
  # SerialPortWrite. With no record written the ramoops header stays invalid and
  # Linux exports nothing, so a black panel left no evidence at all.
  gEfiMdePkgTokenSpaceGuid.PcdDebugPrintErrorLevel|0x80000FFF


[PcdsFeatureFlag]
  gEfiMdeModulePkgTokenSpaceGuid.PcdSupportUpdateCapsuleReset|FALSE
  gEfiMdeModulePkgTokenSpaceGuid.PcdSupportProcessCapsuleAtRuntime|FALSE

[LibraryClasses]
  MemoryMapLib|daguPkg/Library/MemoryMapLib/MemoryMapLib.inf
  ConfigurationMapLib|daguPkg/Library/ConfigurationMapLib/ConfigurationMapLib.inf
  SerialPortLib|daguPkg/Library/RamoopsSerialPortLib/RamoopsSerialPortLib.inf
  DeviceBootManagerLib|SiliciumNullPkg/Library/PlatformBootManagerLibNull/PlatformBootManagerLibNull.inf
  PlatformBootOptionsLib|SiliciumNullPkg/Library/PlatformBootOptionsLibNull/PlatformBootOptionsLibNull.inf
  SecureBootHandlerLib|daguPkg/Library/NullSecureBootHandlerLib/NullSecureBootHandlerLib.inf
  AcpiTableUpdateLib|SiliciumNullPkg/Library/AcpiTableUpdateLibNull/AcpiTableUpdateLibNull.inf
  RamManagerLib|SiliciumNullPkg/Library/RamManagerLibNull/RamManagerLibNull.inf
  UniXNULib|UniXNUPkg/Library/UniXNULib/UniXNULib.inf
  FdtLib|MdePkg/Library/BaseFdtLib/BaseFdtLib.inf
  CapsuleLib|MdeModulePkg/Library/DxeCapsuleLibNull/DxeCapsuleLibNull.inf

[Components]
  UniXNUPkg/Application/UniXNU/UniXNU.inf
  UniXNUPkg/Driver/UniXNUDxe/UniXNUDxe.inf

[Components]
  daguPkg/Drivers/InheritedFbDxe/InheritedFbDxe.inf

[LibraryClasses]
  ResetSystemLib|daguPkg/Library/DaguResetSystemLib/DaguResetSystemLib.inf
  HwResetSystemLib|daguPkg/Library/DaguResetSystemLib/DaguResetSystemLib.inf
  DaguSpmiLib|daguPkg/Library/DaguSpmiLib/DaguSpmiLib.inf
  DaguRpmhLib|daguPkg/Library/DaguRpmhLib/DaguRpmhLib.inf

[Components]
  daguPkg/Drivers/DaguButtonsDxe/DaguButtonsDxe.inf

[Components]
  MdeModulePkg/Universal/Disk/UnicodeCollation/EnglishDxe/EnglishDxe.inf
  MdeModulePkg/Universal/Disk/DiskIoDxe/DiskIoDxe.inf
  FatPkg/EnhancedFatDxe/Fat.inf
  daguPkg/Drivers/DaguRamPayloadDxe/DaguRamPayloadDxe.inf
  daguPkg/Application/DaguPayloadCheck/DaguPayloadCheck.inf
  daguPkg/Application/DaguPayload64Check/DaguPayload64Check.inf
  daguPkg/Application/DaguMemoryDiag/DaguMemoryDiag.inf

[Components]
  DarwinBootPkg/Driver/DarwinBoot.inf

#
# Stock SM8250-AC binaries imported from this handset's own XBL. See
# Binaries/manifest.json for the exact provenance of each file, and
# Include/APRIORI.inc for the dispatch order.
#
[Components]
  daguPkg/Binaries/QcomPkg/Drivers/EnvDxe/EnvDxe.inf
  daguPkg/Binaries/QcomPkg/Drivers/QcomWDogDxe/QcomWDogDxe.inf
  daguPkg/Binaries/QcomPkg/Drivers/SmemDxe/SmemDxe.inf
  daguPkg/Binaries/QcomPkg/Drivers/DALSys/DALSys.inf
  daguPkg/Binaries/QcomPkg/Drivers/HWIODxeDriver/HWIODxeDriver.inf
  daguPkg/Binaries/QcomPkg/Drivers/ChipInfo/ChipInfo.inf
  daguPkg/Binaries/QcomPkg/Drivers/PlatformInfoDxeDriver/PlatformInfoDxeDriver.inf
  daguPkg/Binaries/QcomPkg/Drivers/HALIOMMU/HALIOMMU.inf
  daguPkg/Binaries/QcomPkg/Drivers/ULogDxe/ULogDxe.inf
  daguPkg/Binaries/QcomPkg/Drivers/CmdDbDxe/CmdDbDxe.inf
  daguPkg/Binaries/QcomPkg/Drivers/PwrUtilsDxe/PwrUtilsDxe.inf
  daguPkg/Binaries/QcomPkg/Drivers/NpaDxe/NpaDxe.inf
  daguPkg/Binaries/QcomPkg/Drivers/RpmhDxe/RpmhDxe.inf
  daguPkg/Binaries/QcomPkg/Drivers/PdcDxe/PdcDxe.inf
  daguPkg/Binaries/QcomPkg/Drivers/VcsDxe/VcsDxe.inf
  daguPkg/Binaries/QcomPkg/Drivers/ClockDxe/ClockDxe.inf
  daguPkg/Binaries/QcomPkg/Drivers/SPMI/SPMI.inf
  daguPkg/Binaries/QcomPkg/Drivers/ShmBridgeDxe/ShmBridgeDxe.inf
  daguPkg/Binaries/QcomPkg/Drivers/ScmDxe/ScmDxe.inf
  daguPkg/Binaries/QcomPkg/Drivers/DALTLMM/DALTLMM.inf
  daguPkg/Binaries/QcomPkg/Drivers/PmicDxe/PmicDxe.inf
  daguPkg/Binaries/QcomPkg/Drivers/FeatureEnablerDxe/FeatureEnablerDxe.inf
  daguPkg/Binaries/QcomPkg/Drivers/DDRInfoDxe/DDRInfoDxe.inf
  daguPkg/Binaries/QcomPkg/Drivers/SPI/SPI.inf
  daguPkg/Binaries/QcomPkg/Drivers/I2C/I2C.inf
  daguPkg/Drivers/DaguDisplayDepexDxe/DaguDisplayDepexDxe.inf
  daguPkg/Binaries/QcomPkg/Drivers/DisplayDxe/DisplayDxe.inf
  daguPkg/Binaries/QcomPkg/Drivers/PILProxyDxe/PILProxyDxe.inf
  daguPkg/Binaries/QcomPkg/Drivers/PILDxe/PILDxe.inf
  daguPkg/Binaries/QcomPkg/Drivers/SPSSDxe/SPSSDxe.inf
  daguPkg/Binaries/QcomPkg/Drivers/CPRDxe/CPRDxe.inf
  daguPkg/Binaries/QcomPkg/Drivers/AdcDxe/AdcDxe.inf
  daguPkg/Binaries/QcomPkg/Drivers/TsensDxe/TsensDxe.inf
  daguPkg/Binaries/QcomPkg/Drivers/LimitsDxe/LimitsDxe.inf
  daguPkg/Binaries/QcomPkg/Drivers/GpiDxe/GpiDxe.inf
  daguPkg/Binaries/QcomPkg/Drivers/UFSDxe/UFSDxe.inf
