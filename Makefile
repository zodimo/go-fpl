.PHONY: help release verify tidy test

MODULES := fpl either maybe examples
PUBLISHABLE_MODULES := fpl either maybe

help:
	@echo "go-fpl multi-module monorepo"
	@echo ""
	@echo "Targets:"
	@echo "  release  MODULE=<fpl|either|maybe> BUMP=<patch|minor|major>"
	@echo "           Create the next per-module semver tag (e.g. either/v0.4.1)."
	@echo "           Set DRY_RUN=1 to print the computed tag without creating it."
	@echo "  verify   go build + go vet in every module"
	@echo "  tidy     go mod tidy in every module"
	@echo "  test     go test ./... in every module"

# ---------------------------------------------------------------------------
# release
# ---------------------------------------------------------------------------
VALID_MODULE := fpl either maybe
VALID_BUMP := patch minor major

release:
	@MODULE="$(MODULE)"; BUMP="$(BUMP)"; DRY_RUN="$(DRY_RUN)"; \
	ok=0; for m in $(VALID_MODULE); do [ "$$MODULE" = "$$m" ] && ok=1; done; \
	[ "$$ok" = "1" ] || { echo "Error: MODULE must be one of: $(VALID_MODULE)"; echo "Usage: make release MODULE=<fpl|either|maybe> BUMP=<patch|minor|major>"; exit 2; }; \
	ok=0; for b in $(VALID_BUMP); do [ "$$BUMP" = "$$b" ] && ok=1; done; \
	[ "$$ok" = "1" ] || { echo "Error: BUMP must be one of: $(VALID_BUMP)"; echo "Usage: make release MODULE=<fpl|either|maybe> BUMP=<patch|minor|major>"; exit 2; }; \
	CURRENT=$$(git tag -l "$$MODULE/v*" | sort -V | tail -n1); \
	CURRENT=$${CURRENT:-$$MODULE/v0.0.0}; \
	VER=$$(echo "$$CURRENT" | sed "s|^$$MODULE/v||"); \
	MAJOR=$$(echo "$$VER" | awk -F. '{print $$1}'); \
	MINOR=$$(echo "$$VER" | awk -F. '{print $$2}'); \
	PATCH=$$(echo "$$VER" | awk -F. '{print $$3}'); \
	case "$$BUMP" in \
	  patch) PATCH=$$((PATCH + 1)) ;; \
	  minor) MINOR=$$((MINOR + 1)); PATCH=0 ;; \
	  major) MAJOR=$$((MAJOR + 1)); MINOR=0; PATCH=0 ;; \
	esac; \
	NEW_TAG="$$MODULE/v$$MAJOR.$$MINOR.$$PATCH"; \
	echo "Current: $$CURRENT"; \
	echo "New:     $$NEW_TAG"; \
	if [ "$$DRY_RUN" = "1" ]; then echo "(dry-run: tag not created)"; \
	else git tag "$$NEW_TAG"; echo "Created tag $$NEW_TAG"; fi

# ---------------------------------------------------------------------------
# verify / tidy / test
# ---------------------------------------------------------------------------
verify:
	@for m in $(MODULES); do \
		echo "== verify $$m =="; \
		(cd $$m && go build -o /dev/null ./... && go vet ./...) || exit 1; \
	done

tidy:
	@for m in $(MODULES); do \
		echo "== tidy $$m =="; \
		(cd $$m && go mod tidy) || exit 1; \
	done

test:
	@for m in $(MODULES); do \
		echo "== test $$m =="; \
		(cd $$m && go test ./...) || exit 1; \
	done
