# Stock Qualcomm driver load order for this handset's SM8250-AC (kona v2.1)
# platform. Every Binaries/dagu entry is imported byte-identical from this
# phone's own XBL (see Binaries/manifest.json) so the MDSS / DSI / PMIC /
# RPMh glue matches the silicon exactly. EDK2 modules stay in source form.
#
# The display stack is the reason this list exists: the panel is a video-mode
# dual-DSI part, so nothing is visible unless the vendor DisplayDxe re-arms the
# DSI link after the bootloader hands over.

APRIORI DXE {
  INF MdeModulePkg/Core/Dxe/DxeMain.inf
  INF MdeModulePkg/Universal/PCD/Dxe/Pcd.inf

  INF daguPkg/Binaries/QcomPkg/Drivers/EnvDxe/EnvDxe.inf
  # QcomWDogDxe must come up before anything that can hang: ABL leaves with the
  # PMIC watchdog enabled ("QcomChargerDxe:: ChargerPlatform_Init Enabled WDOG."),
  # and a HARD RESET by PS_HOLD is what a starved PMIC watchdog looks like.
  INF daguPkg/Binaries/QcomPkg/Drivers/QcomWDogDxe/QcomWDogDxe.inf

  INF MdeModulePkg/Universal/ReportStatusCodeRouter/RuntimeDxe/ReportStatusCodeRouterRuntimeDxe.inf
  INF MdeModulePkg/Universal/StatusCodeHandler/RuntimeDxe/StatusCodeHandlerRuntimeDxe.inf
  INF MdeModulePkg/Core/RuntimeDxe/RuntimeDxe.inf
  INF ArmPkg/Drivers/CpuDxe/CpuDxe.inf
  INF ArmPkg/Drivers/ArmGicDxe/ArmGicDxe.inf
  INF EmbeddedPkg/MetronomeDxe/MetronomeDxe.inf
  INF ArmPkg/Drivers/TimerDxe/TimerDxe.inf

  INF daguPkg/Binaries/QcomPkg/Drivers/SmemDxe/SmemDxe.inf
  INF daguPkg/Binaries/QcomPkg/Drivers/DALSys/DALSys.inf
  INF daguPkg/Binaries/QcomPkg/Drivers/HWIODxeDriver/HWIODxeDriver.inf
  INF daguPkg/Binaries/QcomPkg/Drivers/ChipInfo/ChipInfo.inf
  INF daguPkg/Binaries/QcomPkg/Drivers/PlatformInfoDxeDriver/PlatformInfoDxeDriver.inf
  INF daguPkg/Binaries/QcomPkg/Drivers/HALIOMMU/HALIOMMU.inf
  INF daguPkg/Binaries/QcomPkg/Drivers/ULogDxe/ULogDxe.inf
  INF daguPkg/Binaries/QcomPkg/Drivers/CmdDbDxe/CmdDbDxe.inf
  INF daguPkg/Binaries/QcomPkg/Drivers/PwrUtilsDxe/PwrUtilsDxe.inf
  INF daguPkg/Binaries/QcomPkg/Drivers/NpaDxe/NpaDxe.inf
  INF daguPkg/Binaries/QcomPkg/Drivers/RpmhDxe/RpmhDxe.inf
  INF daguPkg/Binaries/QcomPkg/Drivers/PdcDxe/PdcDxe.inf
  INF daguPkg/Binaries/QcomPkg/Drivers/VcsDxe/VcsDxe.inf
  INF daguPkg/Binaries/QcomPkg/Drivers/ClockDxe/ClockDxe.inf
  INF daguPkg/Binaries/QcomPkg/Drivers/SPMI/SPMI.inf
  INF daguPkg/Binaries/QcomPkg/Drivers/ShmBridgeDxe/ShmBridgeDxe.inf
  INF daguPkg/Binaries/QcomPkg/Drivers/ScmDxe/ScmDxe.inf
  INF daguPkg/Binaries/QcomPkg/Drivers/DALTLMM/DALTLMM.inf
  INF daguPkg/Binaries/QcomPkg/Drivers/PmicDxe/PmicDxe.inf
  INF daguPkg/Binaries/QcomPkg/Drivers/FeatureEnablerDxe/FeatureEnablerDxe.inf
  INF daguPkg/Binaries/QcomPkg/Drivers/DDRInfoDxe/DDRInfoDxe.inf

  INF daguPkg/Binaries/QcomPkg/Drivers/UFSDxe/UFSDxe.inf

  INF MdeModulePkg/Universal/Disk/UnicodeCollation/EnglishDxe/EnglishDxe.inf
  INF MdeModulePkg/Universal/Disk/DiskIoDxe/DiskIoDxe.inf
  INF FatPkg/EnhancedFatDxe/Fat.inf

  INF daguPkg/Binaries/QcomPkg/Drivers/SPI/SPI.inf
  INF daguPkg/Binaries/QcomPkg/Drivers/I2C/I2C.inf

  INF daguPkg/Drivers/DaguDisplayDepexDxe/DaguDisplayDepexDxe.inf

!if $(USE_CUSTOM_DISPLAY_DRIVER) == 1
  INF daguPkg/Binaries/QcomPkg/Drivers/DisplayDxe/DisplayDxe.inf
!else
  INF daguPkg/Drivers/InheritedFbDxe/InheritedFbDxe.inf
!endif

  INF daguPkg/Binaries/QcomPkg/Drivers/PILProxyDxe/PILProxyDxe.inf
  INF daguPkg/Binaries/QcomPkg/Drivers/PILDxe/PILDxe.inf
  INF daguPkg/Binaries/QcomPkg/Drivers/SPSSDxe/SPSSDxe.inf
!if $(USE_CUSTOM_DISPLAY_DRIVER) == 1
  INF daguPkg/Binaries/QcomPkg/Drivers/CPRDxe/CPRDxe.inf
!endif

  INF MdeModulePkg/Universal/WatchdogTimerDxe/WatchdogTimer.inf
  INF MdeModulePkg/Universal/SecurityStubDxe/SecurityStubDxe.inf
  INF EmbeddedPkg/EmbeddedMonotonicCounter/EmbeddedMonotonicCounter.inf
  INF EmbeddedPkg/RealTimeClockRuntimeDxe/RealTimeClockRuntimeDxe.inf
  INF MdeModulePkg/Universal/PrintDxe/PrintDxe.inf
  INF MdeModulePkg/Universal/DevicePathDxe/DevicePathDxe.inf
  INF MdeModulePkg/Universal/CapsuleRuntimeDxe/CapsuleRuntimeDxe.inf
  INF MdeModulePkg/Universal/HiiDatabaseDxe/HiiDatabaseDxe.inf
  INF MdeModulePkg/Universal/BdsDxe/BdsDxe.inf

  INF daguPkg/Binaries/QcomPkg/Drivers/AdcDxe/AdcDxe.inf
  INF daguPkg/Binaries/QcomPkg/Drivers/TsensDxe/TsensDxe.inf
  INF daguPkg/Binaries/QcomPkg/Drivers/LimitsDxe/LimitsDxe.inf
  INF daguPkg/Binaries/QcomPkg/Drivers/GpiDxe/GpiDxe.inf

  INF daguPkg/Drivers/DaguButtonsDxe/DaguButtonsDxe.inf
  INF daguPkg/Drivers/DaguRamPayloadDxe/DaguRamPayloadDxe.inf
  INF DarwinBootPkg/Driver/DarwinBoot.inf

  INF EmbeddedPkg/SimpleTextInOutSerial/SimpleTextInOutSerial.inf
  INF MdeModulePkg/Universal/Console/ConPlatformDxe/ConPlatformDxe.inf
  INF MdeModulePkg/Universal/Console/ConSplitterDxe/ConSplitterDxe.inf
  INF MdeModulePkg/Universal/Console/GraphicsConsoleDxe/GraphicsConsoleDxe.inf

  INF UniXNUPkg/Driver/UniXNUDxe/UniXNUDxe.inf
}
