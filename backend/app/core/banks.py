from dataclasses import dataclass
from typing import Dict, List, Optional
import re
from fastapi import HTTPException

TICKER_REGEX = re.compile(r"^[A-Za-z0-9.\-^]{1,12}$")


@dataclass(frozen=True)
class BankAsset:
    ticker: str
    short_name: str
    company_name: str
    category: str
    is_benchmark: bool = False


BANK_ASSETS: List[BankAsset] = [
    # --- BUMN / Afiliasi (5) ---
    BankAsset("BBRI.JK", "Bank BRI", "PT Bank Rakyat Indonesia (Persero) Tbk", "BUMN / Afiliasi"),
    BankAsset("BMRI.JK", "Bank Mandiri", "PT Bank Mandiri (Persero) Tbk", "BUMN / Afiliasi"),
    BankAsset("BBNI.JK", "Bank BNI", "PT Bank Negara Indonesia (Persero) Tbk", "BUMN / Afiliasi"),
    BankAsset("BBTN.JK", "Bank BTN", "PT Bank Tabungan Negara (Persero) Tbk", "BUMN / Afiliasi"),
    BankAsset("AGRO.JK", "Bank Raya", "PT Bank Raya Indonesia Tbk", "BUMN / Afiliasi"),

    # --- Swasta Nasional (12) ---
    BankAsset("BBCA.JK", "Bank BCA", "PT Bank Central Asia Tbk", "Swasta Nasional"),
    BankAsset("BNGA.JK", "CIMB Niaga", "PT Bank CIMB Niaga Tbk", "Swasta Nasional"),
    BankAsset("NISP.JK", "OCBC Indonesia", "PT Bank OCBC NISP Tbk", "Swasta Nasional"),
    BankAsset("BDMN.JK", "Bank Danamon", "PT Bank Danamon Indonesia Tbk", "Swasta Nasional"),
    BankAsset("PNBN.JK", "Panin Bank", "PT Bank Pan Indonesia Tbk", "Swasta Nasional"),
    BankAsset("MEGA.JK", "Bank Mega", "PT Bank Mega Tbk", "Swasta Nasional"),
    BankAsset("BNLI.JK", "PermataBank", "PT Bank Permata Tbk", "Swasta Nasional"),
    BankAsset("BNII.JK", "Maybank Indonesia", "PT Bank Maybank Indonesia Tbk", "Swasta Nasional"),
    BankAsset("BBKP.JK", "KB Bank", "PT Bank KB Indonesia Tbk", "Swasta Nasional"),
    BankAsset("BTPN.JK", "SMBC Indonesia (BTPN)", "PT Bank SMBC Indonesia Tbk", "Swasta Nasional"),
    BankAsset("BSIM.JK", "Bank Sinarmas", "PT Bank Sinarmas Tbk", "Swasta Nasional"),
    BankAsset("MAYA.JK", "Bank Mayapada", "PT Bank Mayapada Internasional Tbk", "Swasta Nasional"),

    # --- Syariah (4) ---
    BankAsset("BRIS.JK", "BSI (Bank Syariah Indonesia)", "PT Bank Syariah Indonesia Tbk", "Syariah"),
    BankAsset("BTPS.JK", "BTPN Syariah", "PT Bank BTPN Syariah Tbk", "Syariah"),
    BankAsset("PNBS.JK", "Panin Dubai Syariah", "PT Bank Panin Dubai Syariah Tbk", "Syariah"),
    BankAsset("BANK.JK", "Bank Aladin Syariah", "PT Bank Aladin Syariah Tbk", "Syariah"),

    # --- BPD / Daerah (3) ---
    BankAsset("BJBR.JK", "Bank BJB", "PT Bank Pembangunan Daerah Jawa Barat dan Banten Tbk", "BPD (Daerah)"),
    BankAsset("BJTM.JK", "Bank Jatim", "PT Bank Pembangunan Daerah Jawa Timur Tbk", "BPD (Daerah)"),
    BankAsset("BEKS.JK", "Bank Banten", "PT Bank Pembangunan Daerah Banten (Perseroda) Tbk", "BPD (Daerah)"),

    # --- Bank Digital (5) ---
    BankAsset("ARTO.JK", "Bank Jago", "PT Bank Jago Tbk", "Bank Digital"),
    BankAsset("BBYB.JK", "Bank Neo Commerce (BNC)", "PT Bank Neo Commerce Tbk", "Bank Digital"),
    BankAsset("BBHI.JK", "Allo Bank", "PT Allo Bank Indonesia Tbk", "Bank Digital"),
    BankAsset("AMAR.JK", "Amar Bank", "PT Bank Amar Indonesia Tbk", "Bank Digital"),
    BankAsset("BABP.JK", "MNC Bank", "PT Bank MNC Internasional Tbk", "Bank Digital"),

    # --- Pembanding Pasar / Benchmark (3) ---
    BankAsset("^JKSE", "IHSG", "Indeks Harga Saham Gabungan (BEI)", "Pembanding Pasar", is_benchmark=True),
    BankAsset("^JKLQ45", "Indeks LQ45", "Indeks 45 Saham Paling Likuid BEI", "Pembanding Pasar", is_benchmark=True),
    BankAsset("^JKII", "Jakarta Islamic Index (JII)", "Indeks Saham Syariah Utama BEI", "Pembanding Pasar", is_benchmark=True),
]

BANKS_BY_TICKER: Dict[str, BankAsset] = {asset.ticker: asset for asset in BANK_ASSETS}


def get_asset_info(ticker: str) -> Optional[BankAsset]:
    return BANKS_BY_TICKER.get(ticker.strip().upper())


def list_all_assets() -> List[BankAsset]:
    return list(BANK_ASSETS)


def list_bank_only_assets() -> List[BankAsset]:
    return [asset for asset in BANK_ASSETS if not asset.is_benchmark]


def validate_bank_ticker(ticker: str) -> str:
    cleaned = ticker.strip().upper()
    if not TICKER_REGEX.match(cleaned):
        raise HTTPException(
            status_code=400,
            detail="Format ticker tidak valid. Gunakan kode ticker saham bank BEI yang terdaftar.",
        )
    if cleaned not in BANKS_BY_TICKER:
        raise HTTPException(
            status_code=400,
            detail=(
                f"Ticker '{cleaned}' tidak termasuk dalam daftar resmi 29 saham bank BEI "
                "atau 3 indeks pembanding (^JKSE, ^JKLQ45, ^JKII)."
            ),
        )
    return cleaned
