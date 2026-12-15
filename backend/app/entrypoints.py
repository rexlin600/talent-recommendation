from argparse import ArgumentParser

import uvicorn
from uvicorn.config import LOGGING_CONFIG

from app.core.config import BACKEND_DIR, Settings


def _run_http(target: str, *, host: str, port: int, reload: bool) -> None:
    uvicorn.run(
        target,
        log_config=LOGGING_CONFIG
        | {
            "loggers": LOGGING_CONFIG["loggers"]
            | {
                "app.core.middleware.request_id": {
                    "handlers": ["default"],
                    "level": "INFO",
                    "propagate": False,
                }
            }
        },
        host=host,
        port=port,
        reload=reload,
        reload_dirs=[str(BACKEND_DIR / "app")] if reload else None,
    )


def serve_web(*, reload: bool = False) -> None:
    settings = Settings()
    _run_http(
        "app.apps.web.main:app",
        host=settings.web_host,
        port=settings.web_port,
        reload=reload,
    )


def serve_rpc(*, reload: bool = False) -> None:
    settings = Settings()
    _run_http(
        "app.apps.rpc.main:app",
        host=settings.rpc_host,
        port=settings.rpc_port,
        reload=reload,
    )


def serve_task() -> None:
    from app.apps.task.main import main

    main()


def _main() -> None:
    parser = ArgumentParser(prog="python -m app.entrypoints")
    parser.add_argument(
        "worker", choices=("web", "rpc", "task"), nargs="?", default="web"
    )
    parser.add_argument(
        "--reload", action="store_true", help="enable hot reload for Web or RPC"
    )
    args = parser.parse_args()

    if args.worker == "task":
        if args.reload:
            parser.error("--reload is only supported for Web and RPC")
        serve_task()
    elif args.worker == "rpc":
        serve_rpc(reload=args.reload)
    else:
        serve_web(reload=args.reload)


if __name__ == "__main__":
    _main()
