"""Offline FiberHome HG6243C profile tests.

All tests use sanitized fixtures and a mocked HTTP session. No physical router,
no real credentials, and no network access.
"""

from __future__ import annotations

import json
import sys
import unittest
from pathlib import Path
from unittest.mock import patch

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT))

from auth_handlers import AuthenticationError  # noqa: E402
from connector_executor import ConnectorExecutor, EndpointError  # noqa: E402
from connector_manager import ConnectorManager  # noqa: E402

FIXTURES = ROOT / "tests" / "fixtures" / "fiberhome_hg6243c"
PROFILE_ID = "fiberhome.hg6243c"
LOGIN_REDIRECT = "http://192.168.1.1:80/management/account_self_admin_pldt.asp"


def _load(name: str) -> str:
    return (FIXTURES / name).read_text(encoding="utf-8", errors="ignore")


def _response(text: str, status_code: int = 200, headers=None):
    return FakeResponse(text, status_code=status_code, headers=headers)


class FakeResponse:
    def __init__(self, text="", status_code=200, headers=None):
        self.text = text
        self.status_code = status_code
        self.headers = headers or {"Content-Type": "text/html; charset=utf-8"}
        self.encoding = "utf-8"
        self._bytes = text.encode("utf-8")

    def iter_content(self, chunk_size=8192):
        for index in range(0, len(self._bytes), chunk_size):
            yield self._bytes[index:index + chunk_size]

    def close(self):
        pass


class FakeSession:
    def __init__(self, routes):
        self.headers = {}
        self.auth = None
        self.routes = routes
        self.calls = []

    def request(self, method, url, **kwargs):
        self.calls.append((method, url, kwargs.get("data")))
        for path in sorted(self.routes, key=len, reverse=True):
            if path in url:
                return self.routes[path]
        return FakeResponse("not found", status_code=404)


def _page_routes(login_response=None):
    return {
        "/goform/webLogin": login_response or _response(
            "<html>moved</html>", 302, {"Location": LOGIN_REDIRECT}
        ),
        "/login_inter.asp": _response(_load("login_inter.asp")),
        "/state/deviceInfor.asp": _response(_load("device_infor.asp")),
        "/state/wan_state.asp": _response(_load("wan_state.asp")),
        "/state/opt_power.asp": _response(_load("opt_power.asp")),
        "/state/voip_auth_status.asp": _response(_load("voip_auth_status.asp")),
        "/state/wireless_state.asp": _response(_load("wireless_state.asp")),
        "/internet/dhcp_userlist.asp": _response(_load("dhcp_userlist.asp")),
    }


class Hg6243cTestCase(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.manager = ConnectorManager()
        cls.connector = cls.manager.get(PROFILE_ID)

    def _executor(self, routes=None):
        session = FakeSession(routes or _page_routes())
        executor = ConnectorExecutor(
            self.connector,
            "192.168.1.1",
            {"username": "user", "password": "user1234"},
            manager=self.manager,
            session=session,
        )
        return executor, session


class CatalogTests(Hg6243cTestCase):
    def test_profile_is_registered_for_fiberhome(self):
        report = self.manager.validate()
        self.assertTrue(report.structural_valid, [item.to_dict() for item in report.issues])
        self.assertIn(PROFILE_ID, {connector["id"] for connector in self.manager.connectors})

        equipment = json.loads(
            (ROOT / "config" / "equipment.json").read_text(encoding="utf-8")
        )
        fiberhome = next(
            item for item in equipment["manufacturers"] if item["id"] == "fiberhome"
        )
        self.assertEqual(
            fiberhome["profiles"],
            ["fiberhome.hg6145f1", "fiberhome.hg6243c"],
        )

    def test_profile_uses_the_existing_fiberhome_credential_defaults(self):
        self.assertEqual(self.connector["model"], "HG6243C")
        self.assertEqual(
            self.connector["auth"]["credential_suggestion_key"],
            "fiberhome_observed_defaults",
        )
        suggestion = self.manager.credential_suggestion(
            "fiberhome_observed_defaults"
        )
        self.assertEqual(suggestion["default_gateway"], "192.168.1.1")
        self.assertEqual(suggestion["default_username"], "user")
        self.assertEqual(suggestion["default_password"], "user1234")

    def test_preauth_login_page_identifies_the_profile(self):
        executor, _ = self._executor()
        probe = executor.discover()
        result = self.manager.identify(probe["observations"], phase="pre_auth")
        self.assertIn(PROFILE_ID, result["profile_ids"])

    def test_preauth_identification_tolerates_a_login_action_variant(self):
        # Firmware variants may rename the form action; the page still uses the
        # FiberHome ASP fhencrypt helper and loginPageAccessCheck.
        text = _load("login_inter.asp").replace("webLogin", "signin")
        self.assertNotIn("webLogin", text)
        executor = ConnectorExecutor(
            self.connector, "192.168.1.1", {},
            manager=self.manager,
            session=FakeSession({
                "/login_inter.asp": _response(text),
            }),
        )
        probe = executor.discover()
        result = self.manager.identify(probe["observations"], phase="pre_auth")
        self.assertIn(PROFILE_ID, result["profile_ids"])


class AuthenticationTests(Hg6243cTestCase):
    def test_login_encrypts_both_fields_and_accepts_the_expected_redirect(self):
        executor, session = self._executor()
        executor.connect()

        login_calls = [call for call in session.calls if "/goform/webLogin" in call[1]]
        self.assertEqual(len(login_calls), 1)
        method, _, body = login_calls[0]
        self.assertEqual(method, "POST")
        # Fixed-key AES-128-CBC/PKCS7 over user/user1234.
        self.assertEqual(body["username"], "95c2f81d50c4cef331a26580728e0e36")
        self.assertEqual(body["password"], "faf801db42bc8103620b44b1a2c5810e")
        self.assertTrue(executor.authenticated)

    def test_wrong_login_redirect_is_rejected(self):
        executor, _ = self._executor(_page_routes(
            _response("<html>moved</html>", 302, {"Location": "/wrong.asp"})
        ))
        with self.assertRaises(AuthenticationError):
            executor.connect()

    def test_non_login_redirect_is_still_rejected(self):
        routes = _page_routes()
        routes["/state/deviceInfor.asp"] = _response(
            "<html>moved</html>", 302, {"Location": "/elsewhere.asp"}
        )
        executor, session = self._executor(routes)
        executor.connect()
        calls_before = len(session.calls)
        with self.assertRaises(EndpointError) as raised:
            executor.execute_endpoint("device_info")
        self.assertIn("redirect", str(raised.exception))
        # The redirect must not be followed.
        self.assertEqual(len(session.calls), calls_before + 1)


class ExtractionTests(Hg6243cTestCase):
    def test_collect_returns_observed_metrics_and_collections(self):
        executor, _ = self._executor()
        executor.connect()
        data = executor.collect().to_dict()

        def metric(domain, metric_id):
            entry = data["domains"][domain][metric_id]
            self.assertEqual(entry["availability"], "available")
            return entry["value"]

        self.assertEqual(metric("device_identity", "device.model"), "HG6243C")
        self.assertEqual(metric("device_identity", "device.firmware"), "RP2951")
        self.assertEqual(
            metric("device_identity", "device.hardware"), "WKE2.094.278A01"
        )
        self.assertEqual(metric("device_identity", "device.serial"), "FHTT0000TEST")
        self.assertEqual(
            metric("device_identity", "device.mac_wan"), "02:00:00:00:00:01"
        )
        self.assertEqual(metric("wan", "wan.status"), "Up")
        self.assertEqual(metric("wan", "wan.public_ip"), "203.0.113.10")
        self.assertEqual(metric("wan", "wan.gateway_ip"), "203.0.113.1")
        self.assertEqual(metric("wan", "wan.uptime_s"), 47208)
        self.assertEqual(metric("wan", "wan.vlan_id"), "12")
        self.assertEqual(metric("optical", "optical.tx_power_dbm"), 2.26)
        self.assertEqual(metric("optical", "optical.rx_power_dbm"), -16.23)
        self.assertEqual(metric("optical", "optical.pon_mode"), "GPON")
        self.assertEqual(metric("optical", "optical.loid"), "TESTLOID")
        self.assertEqual(metric("voip", "voip.phone_number"), "2135550100")
        self.assertEqual(metric("voip", "voip.line_status"), "IDLE")
        self.assertEqual(metric("system", "system.uptime_s"), 705773)
        self.assertEqual(metric("system", "system.cpu_percent"), 37.8)
        self.assertEqual(metric("system", "system.memory_percent"), 45.42)

        self.assertEqual(
            data["domains"]["connected_devices"]["devices.count"]["value"], 12
        )
        first = data["devices"][0]
        self.assertEqual(first["hostname"], "test-laptop")
        self.assertEqual(first["ip_address"], "192.168.1.11")
        self.assertEqual(first["mac_address"], "02:00:00:00:00:11")
        self.assertEqual(
            [item["name"] for item in data["collections"]["ssids"]["items"]],
            ["fh_test", "fh_test_ssid2", "fh_test_ssid3", "fh_test_ssid4"],
        )
        self.assertEqual(data["endpoint_errors"], [])


class AppDiscoveryIntegrationTests(Hg6243cTestCase):
    """Exercise the real app discovery/connect path with fixture HTTP."""

    @classmethod
    def setUpClass(cls):
        super().setUpClass()
        # app.py probes at import time; keep that first import offline.
        with patch("gateway.detect_gateway", return_value={
            "gateway": "192.168.1.1", "model": "", "detected": True,
        }):
            import app as app_module
        cls.app_module = app_module

    def setUp(self):
        self.original_state = dict(self.app_module.state)
        self.app_module.state["manager"] = self.manager
        self.app_module.state["discovery"] = None
        self.app_module.state["gateway"] = {
            "gateway": "192.168.1.1", "model": "", "detected": False,
        }

    def tearDown(self):
        self.app_module.state.clear()
        self.app_module.state.update(self.original_state)

    def test_fixture_device_is_discovered_and_connects_end_to_end(self):
        routes = _page_routes()
        # The HG6243C ASP firmware does not serve the legacy JSON API.
        routes["/cgi-bin/ajax"] = _response("bad request", status_code=400)

        class FixtureExecutor(ConnectorExecutor):
            def __init__(self, connector, gateway, credentials=None,
                         manager=None, session=None):
                super().__init__(
                    connector, gateway, credentials or {}, manager=manager,
                    session=FakeSession(routes),
                )

        detection = {
            "gateway": "192.168.1.1", "model": "", "detected": True,
        }
        with patch.object(self.app_module, "detect_gateway",
                          return_value=detection), \
             patch.object(self.app_module, "ConnectorExecutor",
                          FixtureExecutor):
            discovery = self.app_module.run_discovery(
                force=True, manufacturer_id="fiberhome"
            )
            self.assertEqual(discovery["selected_profile"], PROFILE_ID)
            self.assertIn(
                "fiberhome.hg6145f1", [row["id"] for row in discovery["profiles"]]
            )

            client = self.app_module.app.test_client()
            response = client.post("/api/connect", json={
                "gateway": "192.168.1.1",
                "username": "user",
                "password": "user1234",
                "manufacturer_id": "fiberhome",
            })

        self.assertEqual(
            response.status_code, 200, response.get_data(as_text=True)
        )
        self.assertTrue(response.get_json()["ok"])
        self.assertTrue(self.app_module.state["connected"])


if __name__ == "__main__":
    unittest.main()
