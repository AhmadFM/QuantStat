from datetime import datetime, timedelta, timezone
import logging
import re
import time
from typing import Any, Dict, List, Optional, Tuple
from zoneinfo import ZoneInfo

import pandas as pd
import yfinance as yf
from fastapi import HTTPException

from app.core.banks import get_asset_info, validate_bank_ticker
from app.core.config import settings

logger = logging.getLogger("quantstat.market_data")

# Validasi ketat format ticker (generik, dipakai juga oleh unit test dasar)
TICKER_REGEX = re.compile(r"^[A-Za-z0-9.\-^]{1,12}$")
VALID_PERIODS = {"1mo", "3mo", "6mo", "1y", "2y", "3y", "5y", "max"}
MAX_CACHE_ENTRIES = 128

try:
    WIB_TZ = ZoneInfo("Asia/Jakarta")
except Exception:  # pragma: no cover
    WIB_TZ = timezone(timedelta(hours=7))

# Bounded in-memory caches
_CACHE: Dict[Tuple[str, str], Tuple[float, pd.DataFrame]] = {}
_QUOTE_CACHE: Dict[str, Tuple[float, Dict[str, Any]]] = {}
_BATCH_CACHE: Dict[str, Tuple[float, Dict[str, pd.DataFrame]]] = {}


def now_wib() -> datetime:
    return datetime.now(WIB_TZ)


def format_wib(dt: datetime) -> str:
    if dt.tzinfo is None:
        dt = dt.replace(tzinfo=WIB_TZ)
    else:
        dt = dt.astimezone(WIB_TZ)
    return dt.strftime("%Y-%m-%d %H:%M WIB")


def get_idx_market_status(current: Optional[datetime] = None) -> Tuple[str, str]:
    """
    Menentukan status jam operasional reguler Bursa Efek Indonesia (WIB).
    Catatan: Belum memperhitungkan hari libur bursa nasional/cuti bersama.
    """
    dt = current.astimezone(WIB_TZ) if current else now_wib()
    weekday = dt.weekday()  # 0=Senin .. 6=Minggu
    if weekday >= 5:
        return "CLOSED", "Bursa BEI Tutup (Akhir Pekan)"

    minutes = dt.hour * 60 + dt.minute
    # Sesi 1: 09:00 - 12:00 (Senin-Kamis), 09:00 - 11:30 (Jumat)
    s1_end = 11 * 60 + 30 if weekday == 4 else 12 * 60
    # Sesi 2: 13:30 - 16:00 (Senin-Kamis), 14:00 - 16:00 (Jumat)
    s2_start = 14 * 60 if weekday == 4 else 13 * 60 + 30
    s2_end = 16 * 60

    if 9 * 60 <= minutes < s1_end:
        return "OPEN", "Bursa BEI Buka (Sesi 1)"
    if s1_end <= minutes < s2_start:
        return "BREAK", "Istirahat Siang BEI"
    if s2_start <= minutes < s2_end:
        return "OPEN", "Bursa BEI Buka (Sesi 2)"
    return "CLOSED", "Bursa BEI Tutup (Di Luar Jam Perdagangan)"


def validate_ticker(ticker: str) -> str:
    cleaned = ticker.strip().upper()
    if not TICKER_REGEX.match(cleaned):
        raise HTTPException(
            status_code=400,
            detail="Format ticker tidak valid. Gunakan huruf, angka, '.', '-', atau '^' (maks 12 karakter).",
        )
    return cleaned


def _evict_if_full(cache: Dict[Any, Tuple[float, Any]], key: Any) -> None:
    if len(cache) >= MAX_CACHE_ENTRIES and key not in cache:
        oldest_key = min(cache, key=lambda k: cache[k][0])
        cache.pop(oldest_key, None)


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

    if cached_entry is not None:
        cached_time, cached_df = cached_entry
        if now - cached_time < settings.CACHE_TTL_SECONDS:
            return cached_df.copy()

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

    df = hist[["Close"]].dropna().copy()
    df["Return"] = df["Close"].pct_change()
    df = df.dropna()

    _evict_if_full(_CACHE, cache_key)
    _CACHE[cache_key] = (now, df)
    return df.copy()


def get_live_quote(ticker: str) -> Dict[str, Any]:
    """
    Mengambil harga near-realtime (TTL 60 detik) + sparkline intraday dari yfinance.
    """
    clean_ticker = validate_bank_ticker(ticker)
    now = time.time()
    cached_entry = _QUOTE_CACHE.get(clean_ticker)

    if cached_entry is not None:
        cached_time, cached_quote = cached_entry
        if now - cached_time < settings.QUOTE_CACHE_TTL_SECONDS:
            return dict(cached_quote)

    asset = get_asset_info(clean_ticker)
    market_status, market_label = get_idx_market_status()

    try:
        stock = yf.Ticker(clean_ticker)
        daily_hist = stock.history(period="5d", interval="1d", auto_adjust=False)
        intraday_hist = stock.history(period="5d", interval="15m", auto_adjust=False)
    except Exception:
        if cached_entry is not None:
            logger.warning("yfinance quote failed for %s; serving stale quote cache.", clean_ticker)
            return dict(cached_entry[1])
        raise HTTPException(
            status_code=502,
            detail="Gagal mengambil harga terkini dari penyedia pasar eksternal.",
        )

    if daily_hist is None or daily_hist.empty:
        if cached_entry is not None:
            return dict(cached_entry[1])
        raise HTTPException(
            status_code=404,
            detail=f"Harga terkini untuk '{clean_ticker}' tidak ditemukan.",
        )

    daily_clean = daily_hist.dropna(subset=["Close"])
    latest_daily = daily_clean.iloc[-1]
    prev_close = float(daily_clean["Close"].iloc[-2]) if len(daily_clean) >= 2 else float(latest_daily["Close"])

    # Gunakan data intraday terbaru bila tersedia untuk harga & waktu lebih segar
    sparkline: List[float] = []
    if intraday_hist is not None and not intraday_hist.empty:
        intra_clean = intraday_hist.dropna(subset=["Close"])
        if not intra_clean.empty:
            last_price = float(intra_clean["Close"].iloc[-1])
            last_ts = intra_clean.index[-1]
            quote_time = format_wib(last_ts.to_pydatetime())
            sparkline = [round(float(v), 2) for v in intra_clean["Close"].tail(24).tolist()]
        else:
            last_price = float(latest_daily["Close"])
            quote_time = format_wib(daily_clean.index[-1].to_pydatetime())
            sparkline = [round(float(v), 2) for v in daily_clean["Close"].tolist()]
    else:
        last_price = float(latest_daily["Close"])
        quote_time = format_wib(daily_clean.index[-1].to_pydatetime())
        sparkline = [round(float(v), 2) for v in daily_clean["Close"].tolist()]

    change = last_price - prev_close
    change_pct = (change / prev_close) if prev_close > 0 else 0.0

    day_high = float(latest_daily["High"]) if "High" in daily_clean.columns and pd.notna(latest_daily["High"]) else last_price
    day_low = float(latest_daily["Low"]) if "Low" in daily_clean.columns and pd.notna(latest_daily["Low"]) else last_price
    volume = int(latest_daily["Volume"]) if "Volume" in daily_clean.columns and pd.notna(latest_daily["Volume"]) else 0

    quote_data: Dict[str, Any] = {
        "ticker": clean_ticker,
        "short_name": asset.short_name if asset else clean_ticker,
        "company_name": asset.company_name if asset else clean_ticker,
        "category": asset.category if asset else "Lainnya",
        "is_benchmark": asset.is_benchmark if asset else False,
        "last_price": round(last_price, 2),
        "previous_close": round(prev_close, 2),
        "change": round(change, 2),
        "change_pct": round(change_pct, 6),
        "day_high": round(day_high, 2),
        "day_low": round(day_low, 2),
        "volume": volume,
        "sparkline": sparkline,
        "quote_time_wib": quote_time,
        "fetched_at_wib": format_wib(now_wib()),
        "market_status": market_status,
        "market_status_label": market_label,
        "is_delayed": True,
        "data_source": "Yahoo Finance (Near-Realtime, estimasi delay ±10–15 menit)",
    }

    _evict_if_full(_QUOTE_CACHE, clean_ticker)
    _QUOTE_CACHE[clean_ticker] = (now, quote_data)
    return dict(quote_data)


def get_sector_batch_data(tickers: List[str], period: str = "1y") -> Dict[str, pd.DataFrame]:
    """
    Mengunduh data historis seluruh saham bank dalam 1 kali panggilan batch yf.download(),
    dengan cache server TTL 5 menit + stale-cache fallback.
    """
    if period not in VALID_PERIODS:
        raise HTTPException(
            status_code=400,
            detail=f"Periode tidak valid. Pilih salah satu: {', '.join(sorted(VALID_PERIODS))}",
        )

    cache_key = f"{period}:{','.join(sorted(tickers))}"
    now = time.time()
    cached_entry = _BATCH_CACHE.get(cache_key)

    if cached_entry is not None:
        cached_time, cached_map = cached_entry
        if now - cached_time < settings.OVERVIEW_CACHE_TTL_SECONDS:
            return {k: v.copy() for k, v in cached_map.items()}

    try:
        raw = yf.download(
            tickers=tickers,
            period=period,
            auto_adjust=True,
            group_by="ticker",
            progress=False,
            threads=True,
        )
    except Exception:
        if cached_entry is not None:
            logger.warning("yfinance batch download failed for period=%s; serving stale cache.", period)
            return {k: v.copy() for k, v in cached_entry[1].items()}
        raise HTTPException(
            status_code=502,
            detail="Gagal mengambil data batch sektor perbankan dari Yahoo Finance.",
        )

    if raw is None or raw.empty:
        if cached_entry is not None:
            return {k: v.copy() for k, v in cached_entry[1].items()}
        raise HTTPException(
            status_code=502,
            detail="Data sektor perbankan sementara tidak tersedia.",
        )

    result: Dict[str, pd.DataFrame] = {}
    is_multi = isinstance(raw.columns, pd.MultiIndex)

    for t in tickers:
        try:
            if is_multi:
                if t not in raw.columns.get_level_values(0):
                    continue
                sub = raw[t][["Close"]].dropna().copy()
            else:
                if "Close" not in raw.columns:
                    continue
                sub = raw[["Close"]].dropna().copy()
            if len(sub) < 5:
                continue
            sub["Return"] = sub["Close"].pct_change()
            sub = sub.dropna()
            if len(sub) >= 4:
                result[t] = sub
        except Exception as exc:
            logger.debug("Skipping ticker %s during batch extraction: %s", t, exc)

    if not result and cached_entry is not None:
        return {k: v.copy() for k, v in cached_entry[1].items()}

    _evict_if_full(_BATCH_CACHE, cache_key)
    _BATCH_CACHE[cache_key] = (now, result)
    return {k: v.copy() for k, v in result.items()}
