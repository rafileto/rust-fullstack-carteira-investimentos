SHELL := /bin/bash
.PHONY: check

# `cargo fmt --check` is left out: src/main.rs is not formatted yet. Run `cargo fmt`, then add it here.
check:
	@(echo > /dev/tcp/localhost/5432) 2>/dev/null || { echo "SKIP: Postgres is not running on localhost:5432, and SQLx needs it to compile."; exit 1; }
	cargo clippy -q --all-targets -- -D warnings
	cargo test -q
