
"""
Banking ETL Main Pipeline
"""

import sys
import subprocess
from pathlib import Path
from datetime import datetime

# Project ETL directory
ETL_DIR = Path(__file__).resolve().parent


def run_extraction():
    """Run extraction of all banking source tables."""

    print("\n" + "=" * 50)
    print("BANKING ETL PIPELINE")
    print("=" * 50)

    print(f"Pipeline started at: {datetime.now()}")

    extraction_script = ETL_DIR / "extract_all_tables.py"

    if not extraction_script.exists():
        raise FileNotFoundError(
            f"Extraction script not found: {extraction_script}"
        )

    print("\nSTEP 1: EXTRACTING BANKING DATA")

    subprocess.run(
        [sys.executable, str(extraction_script)],
        check=True,
        cwd=str(ETL_DIR)
    )

    print("\nExtraction completed successfully.")


def main():
    try:
        run_extraction()

        print("\n" + "=" * 50)
        print("PIPELINE EXECUTION COMPLETED")
        print("=" * 50)

    except Exception as error:
        print("\nPIPELINE FAILED")
        print(f"Error: {error}")
        sys.exit(1)


if __name__ == "__main__":
    main()
