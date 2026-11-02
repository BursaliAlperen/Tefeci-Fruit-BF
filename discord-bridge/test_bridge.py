import unittest
from datetime import datetime, timedelta, timezone
from types import SimpleNamespace

from bridge import make_alert


JOB_ID = "12345678-1234-1234-1234-123456789abc"


def fake_message(content: str, minutes_old: int = 0):
    now = datetime.now(timezone.utc)
    return SimpleNamespace(
        content=content,
        embeds=[],
        created_at=now - timedelta(minutes=minutes_old),
        id=987654321,
        guild=SimpleNamespace(id=111222333),
        channel=SimpleNamespace(id=444555666),
        author=SimpleNamespace(id=777888999),
    )


class SpawnAlertValidationTests(unittest.TestCase):
    def test_accepts_fresh_first_sea_mythical_with_full_job_id(self):
        message = fake_message(
            f"Fruit: Kitsune\nRarity: Mythical\nSea: First Sea\n"
            f"Location: Frozen Village\nJobId: {JOB_ID}\nSpawned 2m ago"
        )
        alert, reason = make_alert(message)
        self.assertEqual(reason, "accepted")
        self.assertIsNotNone(alert)
        self.assertEqual(alert["job_id"], JOB_ID)
        self.assertEqual(alert["sea"], "First Sea")

    def test_rejects_short_display_id(self):
        message = fake_message(
            "Fruit: Kitsune\nRarity: Mythical\nSea: First Sea\n"
            "Location: Frozen Village\nJobId: BE9817A4"
        )
        alert, reason = make_alert(message)
        self.assertIsNone(alert)
        self.assertIn("full Roblox JobId", reason)

    def test_rejects_other_sea(self):
        message = fake_message(
            f"Fruit: Kitsune\nRarity: Mythical\nSea: Second Sea\n"
            f"Location: Green Zone\nJobId: {JOB_ID}"
        )
        alert, reason = make_alert(message)
        self.assertIsNone(alert)
        self.assertIn("First Sea", reason)

    def test_rejects_non_target_rarity(self):
        message = fake_message(
            f"Fruit: Light\nRarity: Rare\nSea: First Sea\n"
            f"Location: Frozen Village\nJobId: {JOB_ID}"
        )
        alert, reason = make_alert(message)
        self.assertIsNone(alert)
        self.assertIn("Legendary/Mythical", reason)

    def test_rejects_expired_spawn(self):
        message = fake_message(
            f"Fruit: Kitsune\nRarity: Mythical\nSea: First Sea\n"
            f"Location: Frozen Village\nJobId: {JOB_ID}\nSpawned 21m ago"
        )
        alert, reason = make_alert(message)
        self.assertIsNone(alert)
        self.assertIn("stale alert", reason)

    def test_infers_first_sea_only_from_known_first_sea_island(self):
        message = fake_message(
            f"Fruit: Dough\nRarity: Mythical\nLocation: Frozen Village\n"
            f"JobId: {JOB_ID}"
        )
        alert, reason = make_alert(message)
        self.assertEqual(reason, "accepted")
        self.assertEqual(alert["sea"], "First Sea")


if __name__ == "__main__":
    unittest.main()
