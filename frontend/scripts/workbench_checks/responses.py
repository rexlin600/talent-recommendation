"""Read and simulate the workbench API's data envelope in browser checks."""

from collections.abc import Callable

from playwright.sync_api import APIRequestContext, Route


def response_data(request: APIRequestContext, path: str) -> dict:
    response = request.get(path)
    assert response.ok, f"API returned {response.status}"
    return response.json()["data"]


def mock_data(payload: dict) -> Callable[[Route], None]:
    def fulfill(route: Route) -> None:
        route.fulfill(json={"status": "ok", "msg": "", "data": payload})

    return fulfill
