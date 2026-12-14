#!/usr/bin/env python3
"""
Level 9.12 — referência host da validação Store/persist (sem I/O no device).

NÃO declara armazenamento seguro válido.
SFS4: apenas reconhecimento de magic + limites observados (modo diagnóstico).
"""
from __future__ import annotations

from dataclasses import dataclass
from enum import Enum
from pathlib import Path
from typing import BinaryIO

# Limites fundamentados em evidência L9.5–L9.11 (persist física real):
#   observado: 4096 (pós-stock SFS4), 18432 (pré-stock)
#   tmpfs efémero 22528 NÃO é aceite como referência de stock.
STORE_MIN_BYTES = 4096
STORE_MAX_BYTES = 65536  # cobre 18432 observado; rejeita lixo enorme
# 4096 e 18432 são ambos múltiplos de 512; 18432 NÃO é múltiplo de 4096.
STORE_ALIGN = 512
AUTH_BYTES = 152
SFS4_MAGIC = b"SFS4"


class StoreStruct(str, Enum):
    ABSENT = "absent"
    EMPTY = "empty"
    IS_DIR = "is_dir"
    READ_ERROR = "read_error"
    TRUNCATED = "truncated"  # < MIN
    TOO_LARGE = "too_large"
    BAD_ALIGN = "bad_align"
    UNKNOWN_MAGIC = "unknown_magic"
    DIAG_SFS4_MAGIC = "diag_sfs4_magic"  # magic OK; estrutura completa NÃO validada
    UNSAFE_RW = "unsafe_rw"
    TMPFS = "tmpfs"


@dataclass
class PersistMountInfo:
    source: str
    target: str
    fstype: str
    opts: str

    @property
    def is_ro(self) -> bool:
        parts = self.opts.replace(",", " ").split()
        return "ro" in parts

    @property
    def is_rw(self) -> bool:
        parts = self.opts.replace(",", " ").split()
        return "rw" in parts

    @property
    def is_tmpfs(self) -> bool:
        return self.fstype == "tmpfs"

    @property
    def is_physical_persist(self) -> bool:
        s = self.source
        return ("mmcblk" in s and "p22" in s) or s.endswith("/by-name/persist") or "persist" in s


@dataclass
class StoreAssessment:
    struct: StoreStruct
    magic: str  # none|SFS4|unknown|<hex>
    size: int
    available: bool  # mount+files+bounds path OK for bootstrap attempt
    ready: bool  # available AND diag_sfs4_magic AND RO physical — NOT "TEE valid"
    detail: str


def classify_store_bytes(data: bytes | None, *, is_dir: bool = False, read_error: bool = False) -> StoreAssessment:
    if read_error:
        return StoreAssessment(StoreStruct.READ_ERROR, "none", -1, False, False, "read_error")
    if is_dir:
        return StoreAssessment(StoreStruct.IS_DIR, "none", -1, False, False, "path_is_directory")
    if data is None:
        return StoreAssessment(StoreStruct.ABSENT, "none", -1, False, False, "missing")
    size = len(data)
    if size == 0:
        return StoreAssessment(StoreStruct.EMPTY, "none", 0, False, False, "empty")
    if size < STORE_MIN_BYTES:
        return StoreAssessment(StoreStruct.TRUNCATED, "none", size, False, False, "below_min")
    if size > STORE_MAX_BYTES:
        return StoreAssessment(StoreStruct.TOO_LARGE, "none", size, False, False, "above_max")
    if size % STORE_ALIGN != 0:
        return StoreAssessment(StoreStruct.BAD_ALIGN, "none", size, False, False, "not_page_aligned")
    if len(data) < 4:
        return StoreAssessment(StoreStruct.TRUNCATED, "none", size, False, False, "no_magic")
    if data[:4] == SFS4_MAGIC:
        # Diagnostic only — no checksum/field validation (structure not proven in NWd).
        return StoreAssessment(
            StoreStruct.DIAG_SFS4_MAGIC,
            "SFS4",
            size,
            True,
            True,  # candidate for persist.ready IF mount also OK
            "sfs4_magic_only_unvalidated",
        )
    magic = data[:4].hex()
    return StoreAssessment(StoreStruct.UNKNOWN_MAGIC, f"unknown:{magic}", size, False, False, "unknown_magic")


def classify_store_path(path: Path) -> StoreAssessment:
    if path.is_dir():
        return classify_store_bytes(None, is_dir=True)
    if not path.exists():
        return classify_store_bytes(None)
    try:
        data = path.read_bytes()
    except OSError:
        return classify_store_bytes(None, read_error=True)
    return classify_store_bytes(data)


def auth_ok(size: int) -> bool:
    return size == AUTH_BYTES


def evaluate_persist_gate(
    *,
    mount: PersistMountInfo | None,
    store: StoreAssessment,
    auth_size: int | None,
) -> dict:
    """
    Retorna dict de propriedades lógicas.
    ready=1 apenas se: mount físico RO + auth 152 + store diag_sfs4_magic.
    Nunca implica swd/km válidos.
    """
    out = {
        "tokyopro.persist.available": "0",
        "tokyopro.persist.ready": "0",
        "tokyopro.persist.store_magic": store.magic.split(":")[0] if store.magic.startswith("unknown") else store.magic,
        "tokyopro.persist.store_struct": store.struct.value,
        "tokyopro.persist.store_bytes": str(max(store.size, 0)),
        "tokyopro.persist.auth_bytes": str(auth_size if auth_size is not None else -1),
        "tokyopro.persist.source": "unknown",
        "tokyopro.persist.opts": "none",
        "tokyopro.tee.daemon": "0",
        "tokyopro.tee.swd": "0",
        "tokyopro.tee.km": "0",
        "reason": store.detail,
    }
    if mount is None:
        out["reason"] = "no_mount"
        return out
    out["tokyopro.persist.source"] = mount.source
    out["tokyopro.persist.opts"] = mount.opts
    if mount.is_tmpfs:
        out["tokyopro.persist.store_struct"] = StoreStruct.TMPFS.value
        out["reason"] = "tmpfs_refused"
        return out
    if mount.is_rw or not mount.is_ro:
        out["tokyopro.persist.store_struct"] = StoreStruct.UNSAFE_RW.value
        out["reason"] = "not_ro"
        return out
    if not mount.is_physical_persist and "mmcblk" not in mount.source:
        out["reason"] = "non_physical_source"
        return out
    if auth_size is None or not auth_ok(auth_size):
        out["reason"] = f"auth_size_{auth_size}"
        return out
    if store.struct != StoreStruct.DIAG_SFS4_MAGIC:
        out["reason"] = store.detail
        return out
    out["tokyopro.persist.available"] = "1"
    out["tokyopro.persist.ready"] = "1"
    out["reason"] = "persist_ro_sfs4_diag_ready_for_bootstrap_attempt"
    return out


def synthetic_sfs4(size: int) -> bytes:
    """Fixture sintética — NÃO é cópia do Store real do device."""
    if size < 4:
        raise ValueError("size")
    body = bytearray(size)
    body[0:4] = SFS4_MAGIC
    body[4] = 4
    body[6] = 1
    body[8] = 1  # partition index hint (synthetic)
    return bytes(body)
