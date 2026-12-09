from typing import List

import numpy as np
from fastapi import APIRouter, Depends, Query, Request

from app.core.banks import list_all_assets
from app.core.config import settings
from app.core.limiter import limiter
from app.core.security import require_api_key
from app.schemas.banks import (
    BankInfo,
    BankListResponse,
    SectorBankSummary,
    SectorOverviewResponse,
)
from app.services.market_data import (
    format_wib,
    get_idx_market_status,
    get_sector_batch_data,
    now_wib,
)

TRADING_DAYS_PER_YEAR = 252

router = APIRouter(
    prefix="/api/v1/banks",
    tags=["Indonesian Banking Sector"],
    dependencies=[Depends(require_api_key)],
)


@router.get("", response_model=BankListResponse)
@limiter.limit("30/minute")
def get_banks_catalog(request: Request):
    assets = list_all_assets()
    total_benchmarks = sum(1 for a in assets if a.is_benchmark)
    return BankListResponse(
        total_banks=len(assets) - total_benchmarks,
        total_benchmarks=total_benchmarks,
        risk_free_rate=settings.RISK_FREE_RATE,
        assets=[
            BankInfo(
                ticker=a.ticker,
                short_name=a.short_name,
                company_name=a.company_name,
                category=a.category,
                is_benchmark=a.is_benchmark,
            )
            for a in assets
        ],
    )


@router.get("/overview", response_model=SectorOverviewResponse)
@limiter.limit("10/minute")
def get_sector_overview(
    request: Request,
    period: str = Query(default="1y", description="Periode data: 1mo, 3mo, 6mo, 1y, 2y, 3y, 5y"),
):
    assets = list_all_assets()
    tickers = [a.ticker for a in assets]
    batch = get_sector_batch_data(tickers, period=period)
    rf = settings.RISK_FREE_RATE

    items: List[SectorBankSummary] = []
    for asset in assets:
        df = batch.get(asset.ticker)
        if df is None or len(df) < 4:
            continue
        returns = df["Return"].to_numpy(dtype=float)
        last_close = float(df["Close"].iloc[-1])
        daily_change = float(returns[-1])
        mean_daily = float(np.mean(returns))
        std_daily = float(np.std(returns, ddof=1))
        ann_ret = mean_daily * TRADING_DAYS_PER_YEAR
        ann_vol = std_daily * np.sqrt(TRADING_DAYS_PER_YEAR)
        sharpe = (ann_ret - rf) / ann_vol if ann_vol > 0 else 0.0
        var95 = max(0.0, -float(np.percentile(returns, 5)))

        items.append(
            SectorBankSummary(
                ticker=asset.ticker,
                short_name=asset.short_name,
                company_name=asset.company_name,
                category=asset.category,
                is_benchmark=asset.is_benchmark,
                last_close=round(last_close, 2),
                daily_change_pct=round(daily_change, 6),
                annualized_return=round(ann_ret, 4),
                annualized_volatility=round(ann_vol, 4),
                sharpe_ratio=round(sharpe, 4),
                historical_var_95_pct=round(var95, 6),
                data_as_of=df.index[-1].strftime("%Y-%m-%d"),
            )
        )

    market_status, market_label = get_idx_market_status()

    return SectorOverviewResponse(
        period=period,
        risk_free_rate=rf,
        total_loaded=len(items),
        market_status=market_status,
        market_status_label=market_label,
        generated_at=format_wib(now_wib()),
        items=items,
        disclaimer="Data sektor perbankan Indonesia bersifat edukatif & near-realtime (estimasi delay ±10–15 menit dari Yahoo Finance), bukan rekomendasi investasi.",
    )
