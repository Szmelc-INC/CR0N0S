VERSION ?= $(shell git describe --tags --always --dirty 2>/dev/null || echo dev)
PREFIX  ?= $(HOME)/.local
APPDIR   = $(PREFIX)/share/applications
ICONDIR  = $(PREFIX)/share/icons/hicolor
# The file name matches the launcher Szmelc Core writes per user.
LAUNCHER = szmelc-cr0.desktop
# DESKTOP=1 makes `make install` also put a shortcut on the desktop.
DESKTOP ?=
LDFLAGS := -s -w -X github.com/sernik77/CR0N0S/internal/cli.Version=$(VERSION)

.PHONY: build test install desktop-shortcut clean

build:
	CGO_ENABLED=0 go build -trimpath -ldflags '$(LDFLAGS)' -o cr0 ./cmd/cr0

test:
	go vet ./...
	go test ./...

install: build
	install -Dm755 cr0 "$(PREFIX)/bin/cr0"
	install -Dm644 packaging/desktop/$(LAUNCHER) "$(APPDIR)/$(LAUNCHER)"
	install -Dm644 packaging/desktop/cr0.svg "$(ICONDIR)/scalable/apps/cr0.svg"
	for s in 256 128 64 32; do install -Dm644 packaging/desktop/cr0-$$s.png "$(ICONDIR)/$${s}x$$s/apps/cr0.png" || exit 1; done
	@if [ "$(DESKTOP)" = 1 ]; then $(MAKE) --no-print-directory desktop-shortcut; fi

desktop-shortcut:
	@dir=$$(xdg-user-dir DESKTOP 2>/dev/null); dir=$${dir:-$$HOME/Desktop}; \
	install -Dm755 packaging/desktop/$(LAUNCHER) "$$dir/$(LAUNCHER)" && echo "shortcut: $$dir/$(LAUNCHER)"

clean:
	rm -f cr0
