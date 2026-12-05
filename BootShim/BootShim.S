/* Derived from uefi-sheng 329b473d BootShim.S.
 * Copies the firmware volume to FD_BASE, cleans it to the point of coherency and
 * enters it. No console, no pmsg, no disk I/O before the firmware owns the MMU.
 */
_Head:
  adr   x1, _Payload    /* Set _Entry address */
  b     _Start          /* Jump to the real code */

#if REQUIRES_KERNEL_HEADER == 1
_StackBase:
  .quad FD_BASE         /* Text Offset */

_StackSize:
  .quad FD_SIZE + (_Payload - _Head) /* Complete shim and payload */
  .quad 0               /* Flags */
  .quad 0               /* Reserved */
  .quad 0               /* Reserved */
  .quad 0               /* Reserved */
  .ascii "ARM\x64"      /* ARM64 Magic */
  .long 0               /* Reserved */
#endif

_Start:
  /* BISECT BUILD: prove the bootloader reaches this instruction at all.
     Publish one persistent_ram record and then spin forever. A unit that
     stays down with a black screen and no reset reaches this code; a unit
     that returns to Android in under a minute never gets here, and the
     fault is in how the image is loaded or entered, not in the firmware.
     Revert together with the matching BootShim header. */
  ldr   x6,  =0xB0000000
  ldr   w7,  [x6, #0]
  ldr   w11, =0x43474244
  cmp   w7,  w11
  beq   _Spin
  str   w11, [x6, #0]
  mov   w7,  #4
  str   w7,  [x6, #4]
  str   w7,  [x6, #8]
  ldr   w7,  =0x4D494853          /* "SHIM" */
  str   w7,  [x6, #12]
  dsb   sy
  mrs   x9,  ctr_el0
  ubfx  x9,  x9, #16, #4
  mov   x10, #4
  lsl   x9,  x10, x9
  sub   x10, x9, #1
  bic   x8,  x6, x10
  dc    cvac, x8
  dsb   sy

_Spin:
  wfi
  b     _Spin

  /* Unreachable in the bisect build; kept so reversing the patch restores
     the original entry sequence unchanged. */
  mov   x4, x1
  ldr   x5, =FD_BASE
  cmp   x4, x5
  beq   _Entry
  ldr   x6,  =FD_SIZE

_CopyLoop:
  ldp   x2, x3, [x4], #16
  stp   x2, x3, [x5], #16
  subs  x6, x6, #16
  b.ne  _CopyLoop
  ldr   x5, =FD_BASE

_Entry:
  /* Probe: if the ramoops console still holds an invalid header, publish a
     minimal valid Linux persistent_ram record. MMU and D-cache are off here,
     so this is a plain DDR store plus one line clean, and it proves the shim
     ran even when everything after it dies. Once the header is valid this
     leaves it alone, so firmware's RamoopsSerialPortLib keeps appending
     behind the probe instead of losing records to it. */
  ldr   x6,  =0xB0000000
  ldr   w7,  [x6, #0]
  ldr   w11, =0x43474244
  cmp   w7,  w11
  beq   _ProbeDone
  str   w11, [x6, #0]
  mov   w7,  #4
  str   w7,  [x6, #4]
  str   w7,  [x6, #8]
  ldr   w7,  =0x4D494853          /* "SHIM" */
  str   w7,  [x6, #12]
  dsb   sy
  mrs   x9,  ctr_el0
  ubfx  x9,  x9, #16, #4
  mov   x10, #4
  lsl   x9,  x10, x9
  sub   x10, x9, #1
  bic   x8,  x6, x10
  dc    cvac, x8
  dsb   sy

_ProbeDone:
  /* Publish the copied instructions before executing them. */
  dsb   sy
  mrs   x9, ctr_el0
  ubfx  x9, x9, #16, #4
  mov   x10, #4
  lsl   x9, x10, x9
  sub   x10, x9, #1
  bic   x8, x5, x10
  ldr   x7, =FD_SIZE
  add   x7, x5, x7

_CleanLoop:
  dc    cvac, x8
  add   x8, x8, x9
  cmp   x8, x7
  b.lo  _CleanLoop
  dsb   sy
  ic    iallu
  dsb   sy
  isb
  br    x5

_Dead:
  b     _Dead

.text
.ltorg
.align 4

_Payload:
