// SPDX-License-Identifier: BSD-2-Clause-Patent
#include <Uefi.h>
#include <Library/ConfigurationMapLib.h>

// Kona reference values, kept in step with the alioth SM8250-AC platform.
// The imported UEFI Config shim is the sole consumer-facing source of these
// entries. The display thread has to run: the stock DisplayDxe arms the DSI
// link from a worker thread, so with it disabled the panel never gets a
// refresh and the screen stays black. LogFs syncing is on so ULogDxe keeps the
// vendor drivers' records on the logfs partition, which is the only surviving
// trace when the firmware dies before it can draw anything.
STATIC EFI_CONFIGURATION_ENTRY_DESCRIPTOR gConfigurationDescriptor[] = {
  {"NumCpusFuseAddr", 0x5C04C},
  {"SharedIMEMBaseAddr", 0x146BF000},
  {"DloadCookieAddr", 0x01FD3000},
  {"DloadCookieValue", 0x10},
  {"SecPagePoolCount", 0x800},
  {"NumCpus", 8},
  {"NumActiveCores", 8},
  {"MaxCoreCnt", 8},
  {"EarlyInitCoreCnt", 1},
  {"MaxLogFileSize", 0x400000},
  {"UefiMemUseThreshold", 0x77},
  {"SecurityFlag", 0xC4},
  {"ShmBridgememSize", 0xA00000},
  {"PwrBtnShutdownFlag", 0},
  {"EnableShell", 0},
  {"EnableLogFsSyncInRetail", 1},
  {"EnableUefiSecAppDebugLogDump", 0},
  {"AllowNonPersistentVarsInRetail", 1},
  {"EnableMultiThreading", 1},
  {"EnableDisplayThread", 1},
  {"EnableDisplayImageFv", 0},
  {"EnableUfsIOC", 1},
  {"UfsSmmuConfigForOtherBootDev", 1},
  {"EnableSDHCSwitch", 0},
  {"USBHS1_Config", 0}
};

VOID
GetConfigurationMap (
  OUT EFI_CONFIGURATION_ENTRY_DESCRIPTOR **ConfigurationDescriptor,
  OUT UINT8                               *ConfigurationDescriptorCount)
{
  *ConfigurationDescriptor      = gConfigurationDescriptor;
  *ConfigurationDescriptorCount = ARRAY_SIZE (gConfigurationDescriptor);
}
