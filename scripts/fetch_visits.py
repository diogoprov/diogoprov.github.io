"""Summarise site visits per country from GoatCounter.

Input : GOATCOUNTER_KEY (read-only API key, a GitHub Actions secret),
        GC_SITE (GoatCounter code) and GC_SINCE (first day counted, YYYY-MM-DD).
Output: a JSON file (path given as the first argument) with country totals only,
        read by assets/visit-map/visit-map.js. The key never reaches the site.
Run by .github/workflows/visits.yml once a day.
"""
import datetime
import json
import os
import sys
import time
import urllib.error
import urllib.parse
import urllib.request

PAGE = 100  # most rows the API returns per request


def main(out):
    base = f"https://{os.environ['GC_SITE']}.goatcounter.com/api/v0"
    headers = {
        "Authorization": "Bearer " + os.environ["GOATCOUNTER_KEY"],
        "Content-Type": "application/json",
    }
    since = os.environ["GC_SINCE"]
    now = datetime.datetime.now(datetime.timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ")

    def get(path, **query):
        # 04:00 UTC is midnight in Campo Grande, the account's time zone. The
        # API counts countries by whole local days, so midnight UTC would add
        # all of the previous day.
        query.update(start=since + "T04:00:00Z", end=now)
        url = base + path + "?" + urllib.parse.urlencode(query)
        request = urllib.request.Request(url, headers=headers)
        try:
            with urllib.request.urlopen(request, timeout=30) as reply:
                return json.load(reply)
        except urllib.error.HTTPError as err:
            # GoatCounter explains the refusal in the body; show it in the log
            sys.exit(f"GoatCounter {err.code} on {path}: {err.read().decode()[:300]}")

    countries, offset = [], 0
    while True:
        page = get("/stats/locations", limit=PAGE, offset=offset)
        countries += [
            {"id": row["id"], "visits": row["count"]} for row in page["stats"] or []
        ]
        if not page.get("more"):
            break
        offset += PAGE
        time.sleep(0.5)  # stay below the API rate limit

    # Summed here, not read from /stats/total: that one counts by whole hours and
    # would disagree with the countries. Includes visits of unknown country.
    total = sum(c["visits"] for c in countries)
    countries.sort(key=lambda c: -c["visits"])
    with open(out, "w", encoding="utf-8") as f:
        json.dump(
            {"since": since, "updated": now, "total": total, "countries": countries},
            f,
            indent=1,
        )
    print(f"{total} visits, {len(countries)} countries")


if __name__ == "__main__":
    main(sys.argv[1])
