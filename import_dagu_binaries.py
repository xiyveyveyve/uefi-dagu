#!/usr/bin/env python3
"""Import the stock Qualcomm UEFI binaries of this handset's XBL into Binaries/dagu.

The XBL image is a PE32+ EFI executable that carries the original Android boot
loader's FVMAIN. Every DXE driver in that FV is a vendor binary built against the
same SM8250-AC platform the port targets, so reusing them keeps the display, PMIC
and RPMh glue byte-identical to what the phone itself ships.

Output layout (consumed by Platforms/Xiaomi/daguPkg/Include/*.inc):

    Binaries/dagu/QcomPkg/Drivers/<Name>/<Name>.efi
    Binaries/dagu/QcomPkg/Drivers/<Name>/<Name>.inf
    Binaries/dagu/RawFiles/<Name>.<ext>
    Binaries/dagu/manifest.json

Usage:
    python import_dagu_binaries.py --xbl <path to xbl_a.img> [--out Binaries/dagu]
"""
from __future__ import annotations

import argparse
import gzip
import hashlib
import json
import lzma
import struct
import sys
import uuid
from pathlib import Path

FILE_TYPES = {
    0x01: "RAW", 0x02: "FREEFORM", 0x03: "SEC", 0x04: "PEI_CORE",
    0x05: "DXE_CORE", 0x06: "PEIM", 0x07: "DRIVER", 0x08: "COMBINED_PEIM",
    0x09: "APPLICATION", 0x0A: "SMM", 0x0B: "FV_IMAGE",
    0x0C: "COMBINED_SMM_DXE", 0x0D: "SMM_CORE", 0x0E: "MM_STANDALONE",
    0x0F: "MM_CORE_STANDALONE", 0xF0: "PAD",
}

# EDK2 guided-section decompression GUIDs seen in Qualcomm firmware.
LZMA_GUIDS = {
    "ee4e5898-3914-4259-9d6e-dc7bd79403cf",
    "d42ae6bd-1352-4bfb-909a-ca72a6eae889",
    "a31280ad-481e-41b6-95e8-127f4c984779",
}

RAW_SUFFIXES = (".xml", ".bmp", ".cfg", ".prov")


def guid_str(raw: bytes) -> str:
    return str(uuid.UUID(bytes_le=bytes(raw[:16])))


def iter_sections(body: bytes):
    off = 0
    while off + 4 <= len(body):
        size = body[off] | (body[off + 1] << 8) | (body[off + 2] << 16)
        stype = body[off + 3]
        if size < 4 or off + size > len(body):
            return
        yield stype, body[off + 4:off + size]
        off += (size + 3) & ~3


def lzma_decompress_edk2(data: bytes) -> bytes | None:
    for skip in (0, 4, 5, 8, 13):
        try:
            return lzma.decompress(data[skip:], format=lzma.FORMAT_ALONE)
        except Exception:
            continue
    try:
        return lzma.decompress(data, format=lzma.FORMAT_ALONE)
    except Exception:
        return None


def find_fv(image: bytes) -> tuple[int, int]:
    """Return (offset, length) of the first real FV inside the XBL image."""
    pos = 0
    while True:
        pos = image.find(b"_FVH", pos)
        if pos < 0:
            raise SystemExit("no FV header found in the supplied image")
        start = pos - 40
        if start >= 0:
            length = struct.unpack("<Q", image[start + 32:start + 40])[0]
            header_len = struct.unpack("<H", image[start + 48:start + 50])[0]
            if 0x48 <= header_len <= 0x200 and start + length <= len(image):
                return start, length
        pos += 4


def nested_fv_images(body: bytes):
    """Yield decompressed inner FV images carried by one FFS file body."""
    for stype, sdata in iter_sections(body):
        blob = None
        if stype == 0x02:
            guid = guid_str(sdata)
            if guid in LZMA_GUIDS:
                blob = lzma_decompress_edk2(sdata[16:])
            elif sdata[16 + 4:16 + 7] == b"\x1f\x8b\x08":
                # Qualcomm gzip guided section: 16-byte GUID + UINT32 header size + gzip.
                blob = gzip.decompress(sdata[16 + 4:])
        elif stype == 0x17:
            blob = sdata
        if blob is None:
            continue
        if blob[40:44] != b"_FVH":
            # Some Qualcomm guided sections prepend a little framing before the FV.
            pos = blob.find(b"_FVH", 0, 64)
            if pos < 40:
                continue
            blob = blob[pos - 40:]
        yield blob


def walk_fv(fv: bytes, depth: int = 0):
    """Yield (fv_offset, file_guid, ffs_type, body) over one FV and any nested FVs."""
    fv_len = struct.unpack("<Q", fv[32:40])[0]
    ext_hdr = struct.unpack("<H", fv[52:54])[0]
    if ext_hdr:
        ext_size = struct.unpack("<I", fv[ext_hdr + 16:ext_hdr + 20])[0]
        off = ext_hdr + ext_size
    else:
        off = struct.unpack("<H", fv[48:50])[0]
    # Skip alignment padding between the extended header and the first FFS file.
    for delta in range(0, 16, 4):
        cand = off + delta
        if cand + 24 > fv_len:
            break
        if bytes(fv[cand:cand + 16]) != b"\xff" * 16 and fv[cand + 18] in FILE_TYPES \
                and fv[cand + 18] != 0xF0:
            size = fv[cand + 20] | (fv[cand + 21] << 8) | (fv[cand + 22] << 16)
            if size >= 24 and cand + size <= fv_len:
                off = cand
                break

    while off + 24 <= fv_len:
        guid_raw = bytes(fv[off:off + 16])
        ftype = fv[off + 18]
        size = fv[off + 20] | (fv[off + 21] << 8) | (fv[off + 22] << 16)
        if ftype == 0xF0:  # padding file: skip it, the FV may still carry data after it
            if size < 24 or off + size > fv_len:
                return
            off += (size + 7) & ~7
            continue
        if guid_raw == b"\xff" * 16 or ftype not in FILE_TYPES or size < 24:
            return
        body = bytes(fv[off + 24:off + size])
        for inner in nested_fv_images(body):
            if depth < 4:
                yield from walk_fv(inner, depth + 1)
        yield off, guid_raw, ftype, body
        off += (size + 7) & ~7


def extract_payload(body: bytes) -> tuple[bytes | None, str | None]:
    """Return (PE32 image, UI name) for one FFS file body."""
    pe32 = None
    ui = None
    for stype, sdata in iter_sections(body):
        if stype == 0x15:
            ui = sdata.decode("utf-16-le", "replace").rstrip("\x00")
        elif stype in (0x10, 0x12):
            pe32 = sdata
        elif stype == 0x02:
            guid = guid_str(sdata)
            if guid in LZMA_GUIDS:
                decoded = lzma_decompress_edk2(sdata[16:])
                if decoded:
                    inner_pe, inner_ui = extract_payload(decoded)
                    pe32 = pe32 or inner_pe
                    ui = ui or inner_ui
    return pe32, ui


def write_inf(path: Path, name: str, file_guid: str, module_type: str) -> None:
    path.write_text(
        "[Defines]\n"
        "  INF_VERSION    = 0x00010005\n"
        f"  BASE_NAME      = {name}\n"
        f"  FILE_GUID      = {file_guid}\n"
        f"  MODULE_TYPE    = {module_type}\n"
        "  VERSION_STRING = 1.0\n"
        "\n"
        "[Binaries]\n"
        f"  PE32|{name}.efi|*\n",
        encoding="utf-8",
    )


def main() -> int:
    parser = argparse.ArgumentParser()
    parser.add_argument("--xbl", required=True, help="xbl_a.img extracted from this handset")
    parser.add_argument("--out", default="Binaries/dagu", help="output directory")
    args = parser.parse_args()

    image = Path(args.xbl).read_bytes()
    fv_off, fv_len = find_fv(image)
    fv = image[fv_off:fv_off + fv_len]
    print(f"FV at 0x{fv_off:x} length 0x{fv_len:x} sha256 {hashlib.sha256(fv).hexdigest()[:16]}")

    out = Path(args.out)
    drivers_dir = out / "QcomPkg" / "Drivers"
    raw_dir = out / "RawFiles"
    drivers_dir.mkdir(parents=True, exist_ok=True)
    raw_dir.mkdir(parents=True, exist_ok=True)

    manifest = {"xbl_sha256": hashlib.sha256(image).hexdigest(),
                "fv_offset": fv_off, "fv_length": fv_len,
                "drivers": [], "raw_files": []}

    seen = 0
    for off, guid_raw, ftype, body in walk_fv(fv):
        seen += 1
        file_guid = guid_str(guid_raw)
        pe32, ui = extract_payload(body)
        if pe32 and ui and ftype in (0x05, 0x07, 0x09):
            name = ui.strip()
            if not name or not all(c.isalnum() or c in "_-" for c in name):
                print(f"  skip {file_guid} (unusable name {ui!r})")
                continue
            target = drivers_dir / name
            target.mkdir(parents=True, exist_ok=True)
            (target / f"{name}.efi").write_bytes(pe32)
            module_type = "DXE_CORE" if ftype == 0x05 else (
                "UEFI_APPLICATION" if ftype == 0x09 else "DXE_DRIVER")
            write_inf(target / f"{name}.inf", name, file_guid, module_type)
            manifest["drivers"].append({
                "name": name, "guid": file_guid, "ffs_type": FILE_TYPES[ftype],
                "module_type": module_type, "bytes": len(pe32),
                "sha256": hashlib.sha256(pe32).hexdigest(),
                "fv_offset": off})
        elif ftype == 0x02 and ui:
            name = ui.strip()
            payload = None
            for stype, sdata in iter_sections(body):
                if stype in (0x19, 0x18):
                    payload = sdata if stype == 0x19 else sdata[16:]
                    break
            if payload is not None and name.lower().endswith(RAW_SUFFIXES):
                (raw_dir / name).write_bytes(payload)
                manifest["raw_files"].append({
                    "name": name, "guid": file_guid, "bytes": len(payload),
                    "sha256": hashlib.sha256(payload).hexdigest(), "fv_offset": off})

    (out / "manifest.json").write_text(json.dumps(manifest, indent=2), encoding="utf-8")
    print(f"scanned {seen} FFS files: {len(manifest['drivers'])} drivers, "
          f"{len(manifest['raw_files'])} raw resources -> {out}")
    return 0


if __name__ == "__main__":
    sys.exit(main())
