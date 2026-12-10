"""Browser settings and assertions shared by the desktop acceptance suites."""

from playwright.sync_api import Browser, Page, Playwright

DESKTOP_SIZES = ((1280, 720), (1440, 900), (1920, 1080))
ENGINES = ("chromium", "firefox", "webkit")


def launch_browser(
    playwright: Playwright, engine: str, chromium_channel: str | None = None
) -> Browser:
    browser_type = getattr(playwright, engine)
    if engine == "chromium" and chromium_channel:
        return browser_type.launch(channel=chromium_channel)
    return browser_type.launch()


def assert_page_fits(page: Page, message: str = "Page overflows the viewport.") -> None:
    dimensions = page.evaluate(
        "() => ({ viewport: window.innerWidth, content: document.documentElement.scrollWidth })"
    )
    # Fractional column widths can round up by one CSS pixel in the document.
    assert dimensions["content"] <= dimensions["viewport"] + 1, (message, dimensions)


def browser_error_types(page: Page) -> list[str]:
    """Record exception types so failure output cannot include private profile values."""
    errors: list[str] = []
    page.on("pageerror", lambda error: errors.append(type(error).__name__))
    return errors
