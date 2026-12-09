"""Clearly labeled fallback snapshot used when CoinGecko is unavailable."""

import math
from datetime import UTC, datetime, timedelta


MOCK_COINS = [
    {"id": "bitcoin", "symbol": "btc", "name": "Bitcoin", "image": "", "current_price": 67420.5, "market_cap": 1_330_000_000_000, "total_volume": 28_400_000_000, "price_change_percentage_24h": 1.82, "circulating_supply": 19_720_000, "total_supply": 19_720_000, "max_supply": 21_000_000},
    {"id": "ethereum", "symbol": "eth", "name": "Ethereum", "image": "", "current_price": 3542.18, "market_cap": 425_000_000_000, "total_volume": 15_300_000_000, "price_change_percentage_24h": 0.74, "circulating_supply": 120_000_000, "total_supply": 120_000_000, "max_supply": None},
    {"id": "tether", "symbol": "usdt", "name": "Tether", "image": "", "current_price": 1.0, "market_cap": 110_000_000_000, "total_volume": 42_000_000_000, "price_change_percentage_24h": 0.02, "circulating_supply": 110_000_000_000, "total_supply": 110_000_000_000, "max_supply": None},
    {"id": "binancecoin", "symbol": "bnb", "name": "BNB", "image": "", "current_price": 598.41, "market_cap": 88_000_000_000, "total_volume": 1_800_000_000, "price_change_percentage_24h": -0.43, "circulating_supply": 147_000_000, "total_supply": 147_000_000, "max_supply": 200_000_000},
    {"id": "solana", "symbol": "sol", "name": "Solana", "image": "", "current_price": 168.22, "market_cap": 75_000_000_000, "total_volume": 2_100_000_000, "price_change_percentage_24h": 3.21, "circulating_supply": 445_000_000, "total_supply": 578_000_000, "max_supply": None},
    {"id": "usd-coin", "symbol": "usdc", "name": "USDC", "image": "", "current_price": 0.9998, "market_cap": 33_000_000_000, "total_volume": 5_000_000_000, "price_change_percentage_24h": -0.01, "circulating_supply": 33_000_000_000, "total_supply": 33_000_000_000, "max_supply": None},
    {"id": "ripple", "symbol": "xrp", "name": "XRP", "image": "", "current_price": 0.62, "market_cap": 34_000_000_000, "total_volume": 1_400_000_000, "price_change_percentage_24h": -1.16, "circulating_supply": 55_000_000_000, "total_supply": 100_000_000_000, "max_supply": 100_000_000_000},
    {"id": "dogecoin", "symbol": "doge", "name": "Dogecoin", "image": "", "current_price": 0.16, "market_cap": 23_000_000_000, "total_volume": 700_000_000, "price_change_percentage_24h": 2.07, "circulating_supply": 143_000_000_000, "total_supply": 143_000_000_000, "max_supply": None},
    {"id": "toncoin", "symbol": "ton", "name": "Toncoin", "image": "", "current_price": 6.82, "market_cap": 17_000_000_000, "total_volume": 250_000_000, "price_change_percentage_24h": 1.34, "circulating_supply": 2_500_000_000, "total_supply": 5_100_000_000, "max_supply": None},
    {"id": "avalanche-2", "symbol": "avax", "name": "Avalanche", "image": "", "current_price": 36.72, "market_cap": 14_000_000_000, "total_volume": 310_000_000, "price_change_percentage_24h": -2.14, "circulating_supply": 380_000_000, "total_supply": 444_000_000, "max_supply": 720_000_000},
    {"id": "chainlink", "symbol": "link", "name": "Chainlink", "image": "", "current_price": 17.21, "market_cap": 10_000_000_000, "total_volume": 390_000_000, "price_change_percentage_24h": 0.91, "circulating_supply": 587_000_000, "total_supply": 1_000_000_000, "max_supply": 1_000_000_000},
    {"id": "polkadot", "symbol": "dot", "name": "Polkadot", "image": "", "current_price": 7.34, "market_cap": 9_500_000_000, "total_volume": 170_000_000, "price_change_percentage_24h": -0.72, "circulating_supply": 1_300_000_000, "total_supply": 1_400_000_000, "max_supply": None},
]


def mock_coin(coin_id: str) -> dict | None:
    return next((coin.copy() for coin in MOCK_COINS if coin["id"] == coin_id), None)


def mock_chart(coin_id: str, days: int) -> list[list[float]]:
    coin = mock_coin(coin_id) or MOCK_COINS[0]
    end = datetime.now(UTC)
    points = 48
    base = coin["current_price"]
    return [
        [
            (end - timedelta(seconds=(points - index - 1) * days * 86400 / (points - 1))).timestamp() * 1000,
            base * (1 + 0.035 * math.sin(index * 0.39) + 0.012 * math.sin(index * 1.17)),
        ]
        for index in range(points)
    ]
