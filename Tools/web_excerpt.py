"""Read a bounded public-page excerpt using a fresh headless Firefox session."""
import argparse
import importlib.util
import os
from pathlib import Path
import shutil
from urllib.parse import urlsplit

def firefox_path():
    executable = shutil.which("firefox")
    if executable:
        return Path(executable)
    for variable in ("ProgramFiles", "ProgramFiles(x86)"):
        root = os.environ.get(variable)
        if root and (candidate := Path(root) / "Mozilla Firefox" / "firefox.exe").is_file():
            return candidate
    return None

def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("url", nargs="?")
    parser.add_argument("--selector", default="body", help="CSS selector for the relevant text")
    parser.add_argument("--geckodriver", type=Path)
    parser.add_argument("--firefox", type=Path)
    parser.add_argument("--limit", type=int, choices=range(1, 101), metavar="1-100", default=20)
    parser.add_argument("--doctor", action="store_true", help="Check local dependencies without starting Firefox")
    args = parser.parse_args()

    if not args.doctor:
        if not args.url:
            parser.error("provide a public HTTP or HTTPS URL")
        url = urlsplit(args.url)
        if url.scheme not in {"http", "https"} or not url.hostname or url.username or url.password:
            parser.error("provide a public HTTP or HTTPS URL without credentials")

    driver_path = args.geckodriver or shutil.which("geckodriver")
    firefox = args.firefox or firefox_path()
    dependencies = {
        "selenium": importlib.util.find_spec("selenium") is not None,
        "geckodriver": bool(driver_path and Path(driver_path).is_file()),
        "Firefox": bool(firefox and Path(firefox).is_file()),
    }
    if args.doctor or not all(dependencies.values()):
        for label, available in dependencies.items():
            print(f"{label}: {'available' if available else 'missing'}")
        return 0 if all(dependencies.values()) else 1

    from selenium.common.exceptions import WebDriverException
    from selenium.webdriver import Firefox, FirefoxOptions
    from selenium.webdriver.common.by import By
    from selenium.webdriver.firefox.service import Service
    from selenium.webdriver.support import expected_conditions
    from selenium.webdriver.support.ui import WebDriverWait

    options = FirefoxOptions()
    options.binary_location = str(Path(firefox).resolve())
    options.add_argument("-headless")
    # Disable automatic downloads to the normal Downloads directory.
    options.set_preference("browser.download.useDownloadDir", False)
    try:
        with Firefox(options=options, service=Service(str(Path(driver_path).resolve()))) as driver:
            driver.set_page_load_timeout(15)
            driver.get(args.url)
            element = WebDriverWait(driver, 10).until(
                expected_conditions.visibility_of_element_located((By.CSS_SELECTOR, args.selector))
            )
            lines = [line.strip() for line in element.text.splitlines() if line.strip()]
            print(driver.title[:160])
            for line in lines[:args.limit]:
                print(line[:400] + (" [truncated]" if len(line) > 400 else ""))
            if len(lines) > args.limit:
                print("[more lines available]")
    except WebDriverException as error:
        parser.exit(1, f"Firefox read failed: {error.msg.splitlines()[0] if error.msg else type(error).__name__}\n")
    return 0

if __name__ == "__main__":
    raise SystemExit(main())
