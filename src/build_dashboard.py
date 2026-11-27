"""Build the interactive dashboard (docs/index.html) from the cleaned data.

Run from the project root after the notebook has produced data/processed/churn_clean.csv:
    python src/build_dashboard.py
"""
import json
from pathlib import Path

import pandas as pd

ROOT = Path(__file__).resolve().parent.parent
COLUMNS = ["customerid", "customer_name", "plan_type", "contract_type", "acquisition_channel", "age_group",
           "contacted_support", "churned", "monthly_charges", "cltv", "churn_score", "tenure_months",
           "cancellation_reason", "renewal_date"]


def main():
    df = pd.read_csv(ROOT / "data" / "processed" / "churn_clean.csv")
    rows = df[COLUMNS].astype(object).where(df[COLUMNS].notna(), None).to_dict(orient="records")
    for r in rows:
        r["renewal_date"] = str(r["renewal_date"])[:10] if r["renewal_date"] else None
    template = (ROOT / "src" / "dashboard_template.html").read_text(encoding="utf-8")
    page = template.replace("__DATA__", json.dumps(rows).replace("</", "<\\/"))
    out = ROOT / "docs" / "index.html"
    out.parent.mkdir(exist_ok=True)
    out.write_text(page, encoding="utf-8")
    print(f"Wrote {out} ({len(rows)} customers)")


if __name__ == "__main__":
    main()
