#!/bin/sh
exec ntfy serve --listen-http ":${PORT:-3000}"