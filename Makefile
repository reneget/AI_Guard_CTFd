PYTHON ?= python
RUFF ?= ruff
CTFD ?= ../ctfd
CTFD_IMAGE ?= ctfd/ctfd:3.8.9

.PHONY: help lint fmt test docker-test test-all

help:
	@echo "make lint        - ruff check + format check"
	@echo "make fmt         - apply ruff format and safe fixes"
	@echo "make test        - run the plugin tests from CTFD=$(CTFD)"
	@echo "make docker-test - run the plugin tests in $(CTFD_IMAGE)"
	@echo "make test-all    - lint + docker-test"

lint:
	$(RUFF) check .
	$(RUFF) format --check .

fmt:
	$(RUFF) check --fix .
	$(RUFF) format .

test:
	cd $(CTFD) && $(PYTHON) -m pytest CTFd/plugins/ai_guard/tests -p no:randomly -q

docker-test:
	docker run --rm -v "$(CURDIR)":/opt/CTFd/CTFd/plugins/ai_guard:ro -w /opt/CTFd $(CTFD_IMAGE) \
		sh -c 'pip install -q pytest && python -m pytest CTFd/plugins/ai_guard/tests -p no:randomly -q'

test-all: lint docker-test
