import unittest

import httpx
from fastapi import HTTPException

from app import main as api
from app.mock_data import MOCK_COINS, mock_chart, mock_coin


class MockDataTests(unittest.TestCase):
    def test_coin_lookup_returns_a_copy(self):
        coin = mock_coin("bitcoin")
        self.assertIsNotNone(coin)
        coin["name"] = "Changed locally"
        self.assertEqual(mock_coin("bitcoin")["name"], "Bitcoin")

    def test_unknown_coin_has_no_detail_fallback(self):
        self.assertIsNone(mock_coin("not-a-coin"))

    def test_chart_contains_ordered_timestamps_and_positive_prices(self):
        points = mock_chart("bitcoin", 7)
        self.assertEqual(len(points), 48)
        self.assertLess(points[0][0], points[-1][0])
        self.assertTrue(all(price > 0 for _, price in points))

    def test_demo_list_is_not_empty(self):
        self.assertGreaterEqual(len(MOCK_COINS), 10)


class ApiFallbackTests(unittest.IsolatedAsyncioTestCase):
    async def asyncSetUp(self):
        self.original_request = api._coingecko
        api._coingecko = self._upstream_is_offline

    async def asyncTearDown(self):
        api._coingecko = self.original_request

    async def _upstream_is_offline(self, *_args, **_kwargs):
        raise httpx.ConnectError("offline")

    async def test_coin_list_returns_marked_mock_data_when_upstream_is_down(self):
        response = await api.list_coins()

        self.assertEqual(response["source"], "mock")
        self.assertIn("Demo data", response["message"])
        self.assertEqual(len(response["data"]), len(MOCK_COINS))

    async def test_known_coin_has_detail_fallback(self):
        response = await api.get_coin("bitcoin")

        self.assertEqual(response["source"], "mock")
        self.assertEqual(response["data"]["id"], "bitcoin")

    async def test_unknown_coin_detail_returns_404_when_upstream_is_down(self):
        with self.assertRaises(HTTPException) as error:
            await api.get_coin("not-a-coin")

        self.assertEqual(error.exception.status_code, 404)

    async def test_known_coin_has_chart_fallback(self):
        response = await api.get_chart("bitcoin", "7")

        self.assertEqual(response["source"], "mock")
        self.assertEqual(len(response["data"]), 48)

    async def test_unknown_coin_chart_returns_404_when_upstream_is_down(self):
        with self.assertRaises(HTTPException) as error:
            await api.get_chart("not-a-coin", "7")

        self.assertEqual(error.exception.status_code, 404)

    async def test_health_check(self):
        response = await api.health()
        self.assertEqual(response["status"], "ok")


if __name__ == "__main__":
    unittest.main()
