"""Offline FiberHome HG6243C profile tests.

Sanitized fixtures only. No physical router, no real credentials, no network.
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
LOGIN_REDIRECT = "http://192.168.1.1:80/tomenu.html"


def _load(name: str) -> str:
    return (FIXTURES / name).read_text(encoding="utf-8", errors="ignore")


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
        self.request_headers = []

    def request(self, method, url, **kwargs):
        self.calls.append((method, url, kwargs.get("data")))
        self.request_headers.append(dict(self.headers))
        for path in sorted(self.routes, key=len, reverse=True):
            if path in url:
                return self.routes[path]
        return FakeResponse("not found", status_code=404)


def _resp(text, status_code=200, headers=None):
    return FakeResponse(text, status_code=status_code, headers=headers)


def _page_routes(login_response=None):
    return {
        "/goform/webLogin": login_response or _resp(
            "<html>moved</html>",
            302,
            {"Location": LOGIN_REDIRECT, "Set-Cookie": "fhstamp=test; Path=/"},
        ),
        "/login_inter.asp": _resp(_load("login_inter.asp")),
        "/state/deviceInfor.asp": _resp(_load("device_infor.asp")),
        "/state/wan_state.asp": _resp(_load("wan_state.asp")),
        "/state/lan_state.asp": _resp(_load("lan_state.asp")),
        "/state/opt_power.asp": _resp(_load("opt_power.asp")),
        "/state/voip_auth_status.asp": _resp(_load("voip_auth_status.asp")),
        "/state/wireless_state.asp": _resp(_load("wireless_state.asp")),
        "/internet/dhcp_userlist.asp": _resp(_load("dhcp_userlist.asp")),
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

        equipment = json.loads((ROOT / "config" / "equipment.json").read_text(encoding="utf-8"))
        fiberhome = next(item for item in equipment["manufacturers"] if item["id"] == "fiberhome")
        self.assertEqual(fiberhome["profiles"], ["fiberhome.hg6145f1", "fiberhome.hg6243c"])

    def test_preauth_login_page_identifies_the_profile(self):
        executor, _ = self._executor()
        probe = executor.discover()
        result = self.manager.identify(probe["observations"], phase="pre_auth")
        self.assertIn(PROFILE_ID, result["profile_ids"])


class AuthenticationTests(Hg6243cTestCase):
    def test_login_encrypts_both_fields_and_accepts_redirect(self):
        executor, session = self._executor()
        executor.connect()
        login_calls = [call for call in session.calls if "/goform/webLogin" in call[1]]
        self.assertEqual(len(login_calls), 1)
        method, _, body = login_calls[0]
        self.assertEqual(method, "POST")
        # fixed-key AES-128-CBC/PKCS7 lowercase hex for user/user1234
        self.assertEqual(body["username"], "95c2f81d50c4cef331a26580728e0e36")
        self.assertEqual(body["password"], "faf801db42bc8103620b44b1a2c5810e")
        self.assertEqual(
            session.request_headers[-1].get("Referer"),
            "http://192.168.1.1/login_inter.asp",
        )
        self.assertEqual(session.request_headers[-1].get("Origin"), "http://192.168.1.1")
        self.assertTrue(executor.authenticated)

    def test_wrong_login_redirect_is_rejected(self):
        executor, _ = self._executor(_page_routes(_resp("<html>moved</html>", 302, {"Location": "/return2login.asp"})))
        with self.assertRaises(AuthenticationError):
            executor.connect()

    def test_redirect_without_session_cookie_is_rejected(self):
        executor, _ = self._executor(
            _page_routes(_resp("<html>moved</html>", 302, {"Location": LOGIN_REDIRECT}))
        )
        with self.assertRaises(AuthenticationError):
            executor.connect()

    def test_non_login_redirect_with_cookie_is_accepted(self):
        executor, _ = self._executor(
            _page_routes(_resp(
                "<html>moved</html>",
                302,
                {"Location": "http://192.168.1.1:80/management/account_self_admin_pldt.asp",
                 "Set-Cookie": "fhstamp=test; Path=/"},
            ))
        )
        executor.connect()
        self.assertTrue(executor.authenticated)


class ExtractionTests(Hg6243cTestCase):
    def test_collect_returns_observed_metrics(self):
        executor, _ = self._executor()
        executor.connect()
        data = executor.collect().to_dict()

        def metric(domain, metric_id):
            entry = data["domains"][domain][metric_id]
            self.assertEqual(entry["availability"], "available")
            return entry["value"]

        self.assertEqual(metric("device_identity", "device.model"), "HG6243C")
        self.assertEqual(metric("device_identity", "device.firmware"), "RP2951")
        self.assertEqual(metric("device_identity", "device.hardware"), "WKE2.094.278A01")
        self.assertEqual(metric("device_identity", "device.serial"), "FHTT0000TEST")
        self.assertEqual(metric("system", "system.uptime_s"), 705773)
        self.assertEqual(metric("system", "system.cpu_percent"), 37.8)
        self.assertEqual(metric("system", "system.memory_percent"), 45.42)
        self.assertEqual(metric("wan", "wan.status"), "Up")
        self.assertEqual(metric("wan", "wan.connection_name"), "INTERNET")
        self.assertEqual(metric("wan", "wan.connection_type"), "PPPoE")
        self.assertEqual(metric("wan", "wan.vlan_id"), 12)
        self.assertEqual(metric("wan", "wan.uptime_s"), 47208)
        self.assertEqual(metric("wan", "wan.public_ip"), "203.0.113.10")
        self.assertEqual(metric("wan", "wan.gateway_ip"), "203.0.113.1")
        self.assertEqual(metric("wan", "wan.dns_servers"), "203.0.113.1")
        self.assertEqual(metric("wan", "wan.mac"), "02:00:00:00:00:01")
        self.assertEqual(metric("optical", "optical.tx_power_dbm"), 2.26)
        self.assertEqual(metric("optical", "optical.rx_power_dbm"), -16.23)
        self.assertEqual(metric("optical", "optical.temperature_c"), 57.28)
        self.assertEqual(metric("optical", "optical.supply_voltage_v"), 3.34)
        self.assertEqual(metric("optical", "optical.bias_current_ma"), 14.64)
        self.assertEqual(metric("optical", "optical.pon_mode"), "GPON")
        self.assertEqual(metric("voip", "voip.registration_state"), "IDLE")
        self.assertEqual(metric("voip", "voip.phone_number"), "21300000000")
        self.assertEqual(metric("connected_devices", "devices.count"), 12)
        self.assertEqual(data["endpoint_errors"], [])

    def test_collect_loads_lan_devices_and_ssids(self):
        executor, _ = self._executor()
        executor.connect()
        data = executor.collect().to_dict()

        self.assertTrue(data["devices_loaded"])
        self.assertEqual(len(data["devices"]), 12)
        first = data["devices"][0]
        self.assertEqual(first["hostname"], "client-01")
        self.assertEqual(first["ip_address"], "192.168.1.11")
        self.assertEqual(first["mac_address"], "02:00:00:00:00:01")
        self.assertEqual(first["address_source"], "Dynamic")

        lan = data["collections"]["lan_ports"]
        self.assertTrue(lan["loaded"])
        self.assertEqual(lan["items"], [{"name": "LAN IP", "status": "192.168.1.1"}])

        ssids = data["collections"]["ssids"]
        self.assertTrue(ssids["loaded"])
        self.assertEqual(
            [item["name"] for item in ssids["items"]],
            ["HomeWiFi", "HomeWiFi_ssid2", "HomeWiFi_ssid3", "HomeWiFi_ssid4"],
        )


if __name__ == "__main__":
    unittest.main()
