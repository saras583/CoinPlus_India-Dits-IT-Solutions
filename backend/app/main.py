"""Small, beginner-friendly API that normalizes the public CoinGecko API."""

import logging
import os

import httpx
from fastapi import FastAPI, HTTPException, Query
from fastapi.middleware.cors import CORSMiddleware

from .mock_data import MOCK_COINS, mock_chart, mock_coin

logging.basicConfig(level=logging.INFO)
logger = logging.getLogger(__name__)

COINGECKO_API = "https://api.coingecko.com/api/v3"
TIMEOUT_SECONDS = float(os.getenv("UPSTREAM_TIMEOUT_SECONDS", "8"))

app = FastAPI(title="CoinScope Market API", version="1.0.0")
app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],  # Development default; restrict this when hosting publicly.
    allow_methods=["GET"],
    allow_headers=["*"],
)


async def _coingecko(path: str, params: dict | None = None):
    async with httpx.AsyncClient(timeout=TIMEOUT_SECONDS) as client:
        response = await client.get(f"{COINGECKO_API}{path}", params=params)
        response.raise_for_status()
        return response.json()


def _envelope(data, source: str, message: str | None = None) -> dict:
    result = {"data": data, "source": source}
    if message:
        result["message"] = message
    return result


@app.get("/api/health")
async def health() -> dict:
    return {"status": "ok", "service": "CoinScope Market API"}


@app.get("/api/coins")
async def list_coins() -> dict:
    try:
        data = await _coingecko(
            "/coins/markets",
            {
                "vs_currency": "usd",
                "order": "market_cap_desc",
                "per_page": 50,
                "page": 1,
                "sparkline": "false",
                "price_change_percentage": "24h",
            },
        )
        return _envelope(data, "coingecko")
    except (httpx.HTTPError, ValueError) as error:
        logger.warning("Coin list request failed; using labeled demo data: %s", error)
        return _envelope(
            MOCK_COINS,
            "mock",
            "Demo data · live prices are temporarily unavailable",
        )


@app.get("/api/coins/{coin_id}")
async def get_coin(coin_id: str) -> dict:
    try:
        data = await _coingecko(
            f"/coins/{coin_id}",
            {
                "localization": "false",
                "tickers": "false",
                "market_data": "true",
                "community_data": "false",
                "developer_data": "false",
                "sparkline": "false",
            },
        )
        market = data.get("market_data", {})
        normalized = {
            "id": data["id"],
            "symbol": data["symbol"],
            "name": data["name"],
            "image": data.get("image", {}).get("large", ""),
            "current_price": market.get("current_price", {}).get("usd", 0),
            "market_cap": market.get("market_cap", {}).get("usd", 0),
            "total_volume": market.get("total_volume", {}).get("usd", 0),
            "price_change_percentage_24h": market.get("price_change_percentage_24h", 0),
            "circulating_supply": market.get("circulating_supply"),
            "total_supply": market.get("total_supply"),
            "max_supply": market.get("max_supply"),
        }
        return _envelope(normalized, "coingecko")
    except (httpx.HTTPError, ValueError, KeyError) as error:
        fallback = mock_coin(coin_id)
        if fallback is None:
            raise HTTPException(status_code=404, detail="Coin is not in the demo fallback list") from error
        logger.warning("Coin detail request failed; using labeled demo data: %s", error)
        return _envelope(
            fallback,
            "mock",
            "Demo data · live prices are temporarily unavailable",
        )


@app.get("/api/coins/{coin_id}/chart")
async def get_chart(coin_id: str, range: str = Query("1", pattern="^(1|7|30|365)$")) -> dict:
    days = int(range)
    try:
        response = await _coingecko(
            f"/coins/{coin_id}/market_chart",
            {"vs_currency": "usd", "days": days},
        )
        return _envelope(response.get("prices", []), "coingecko")
    except (httpx.HTTPError, ValueError, AttributeError) as error:
        if mock_coin(coin_id) is None:
            raise HTTPException(status_code=404, detail="Coin is not in the demo fallback list") from error
        logger.warning("Chart request failed; using labeled demo data: %s", error)
        return _envelope(
            mock_chart(coin_id, days),
            "mock",
            "Demo chart · live history is temporarily unavailable",
        )
