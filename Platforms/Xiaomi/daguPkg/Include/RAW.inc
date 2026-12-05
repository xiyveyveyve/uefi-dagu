# Raw resources consumed by the vendor DisplayDxe. The panel description is the
# exact L81A part this handset carries (1600x2560, dual DSI, DSC, video mode);
# its GUID is the one the stock firmware used, so DisplayDxe finds it unchanged.

!if $(USE_CUSTOM_DISPLAY_DRIVER) == 1
  FILE FREEFORM = 61B56A1A-AC10-11EC-BD91-679AE72869A8 {
    SECTION UI = "Panel_L81A_42_04_0a_dualdsi_dphy_lcd_vid.xml"
    SECTION RAW = daguPkg/Binaries/RawFiles/Panel_L81A_42_04_0a_dualdsi_dphy_lcd_vid.xml
  }
!endif
