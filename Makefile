.PHONY: check test lint

check:
	bash monitoring/health-check.sh

test:
	bash -n runbooks/*.sh monitoring/*.sh scripts/*.sh

lint:
	shellcheck -x runbooks/*.sh monitoring/*.sh scripts/*.sh || true
