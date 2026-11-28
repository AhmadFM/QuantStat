import logging
import re
import time
from typing import Dict, Tuple
import pandas as pd
import yfinance as yf
from fastapi import HTTPException

from app.core.config import settings

logger = logging.getLogger("quantstat.market_data")

# Validasi ketat format ticker (contoh valid: BBCA.JK, AAPL, BTC-USD, ^JKSE)
TICKER_REGEX = re.compile(r"^[A-Za-z0-9.\-^]{1,12}$")
VALID_PERIODS = {"1mo", "3mo", "6mo", "1y", "2y", "3y", "5y", "max"}
MAX_CACHE_ENTRIES = 128

# Simple bounded in-memory cache: {(ticker, period): (timestamp, dataframe)}
_CACHE: Dict[Tuple[str, str], Tuple[float, pd.DataFrame]] = {}


def validate_ticker(ticker: str) -> str:
    cleaned = ticker.strip().upper()
    if not TICKER_REGEX.match(cleaned):
        raise HTTPException(
            status_code=400,
            detail="Format ticker tidak valid. Gunakan huruf, angka, '.', '-', atau '^' (maks 12 karakter).",
        )
    return cleaned


def get_historical_data(ticker: str, period: str = "1y") -> pd.DataFrame:
    """
    Mengambil data historis saham dari yfinance dengan caching in-memory
    dan stale-cache fallback jika penyedia eksternal mengalami gangguan/rate-limit.
    Mengembalikan DataFrame berisi kolom: ['Close', 'Return']
    """
    clean_ticker = validate_ticker(ticker)
    if period not in VALID_PERIODS:
        raise HTTPException(
            status_code=400,
            detail=f"Periode tidak valid. Pilih salah satu: {', '.join(sorted(VALID_PERIODS))}",
        )

    cache_key = (clean_ticker, period)
    now = time.time()
    cached_entry = _CACHE.get(cache_key)

    # 1. Cek apakah data masih ada di cache dan belum kedaluwarsa
    if cached_entry is not None:
        cached_time, cached_df = cached_entry
        if now - cached_time < settings.CACHE_TTL_SECONDS:
            return cached_df.copy()

    # 2. Jika tidak ada atau sudah kedaluwarsa, tarik dari yfinance
    try:
        stock = yf.Ticker(clean_ticker)
        hist = stock.history(period=period, auto_adjust=True)
    except Exception:
        if cached_entry is not None:
            logger.warning("yfinance failed for %s (%s); serving stale cache fallback.", clean_ticker, period)
            return cached_entry[1].copy()
        raise HTTPException(
            status_code=502,
            detail="Gagal mengambil data dari penyedia pasar eksternal.",
        )

    if hist is None or hist.empty or len(hist) < 5:
        if cached_entry is not None:
            logger.warning("yfinance returned empty for %s (%s); serving stale cache fallback.", clean_ticker, period)
            return cached_entry[1].copy()
        raise HTTPException(
            status_code=404,
            detail=f"Data historis untuk ticker '{clean_ticker}' tidak ditemukan atau terlalu sedikit.",
        )

    # 3. Bersihkan data dan hitung Daily Return
    df = hist[["Close"]].dropna().copy()
    df["Return"] = df["Close"].pct_change()
    df = df.dropna()

    # Evict oldest entry jika cache melebihi batas agar memori tetap terkendali
    if len(_CACHE) >= MAX_CACHE_ENTRIES and cache_key not in _CACHE:
        oldest_key = min(_CACHE, key=lambda k: _CACHE[k][0])
        _CACHE.pop(oldest_key, None)

    # Simpan ke cache
    _CACHE[cache_key] = (now, df)
    return df.copy()