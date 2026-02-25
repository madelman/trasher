PROJECT := Trasher.xcodeproj
SCHEME := Trasher
CONFIGURATION ?= Release
DERIVED_DATA ?= $(CURDIR)/.derived-data
XCODEBUILD ?= xcodebuild

PRODUCT_NAME := Trasher
OUTPUT_BIN := $(DERIVED_DATA)/Build/Products/$(CONFIGURATION)/$(PRODUCT_NAME)

PREFIX ?= /usr/local
BINDIR ?= $(PREFIX)/bin
INSTALL_NAME ?= trasher
INSTALL_PATH := $(BINDIR)/$(INSTALL_NAME)

.PHONY: help build run install uninstall clean

help:
	@echo "Targets:"
	@echo "  make build      Build Trasher with signing disabled"
	@echo "  make run        Build and show trasher help output"
	@echo "  make install    Install binary to $(INSTALL_PATH)"
	@echo "  make uninstall  Remove installed binary from $(INSTALL_PATH)"
	@echo "  make clean      Remove derived data at $(DERIVED_DATA)"

build:
	$(XCODEBUILD) -project "$(PROJECT)" -scheme "$(SCHEME)" -configuration "$(CONFIGURATION)" -derivedDataPath "$(DERIVED_DATA)" CODE_SIGNING_ALLOWED=NO CODE_SIGNING_REQUIRED=NO build
	@test -x "$(OUTPUT_BIN)" || (echo "Build failed: binary not found at $(OUTPUT_BIN)" >&2; exit 1)

run: build
	"$(OUTPUT_BIN)" -h

install: build
	install -d "$(BINDIR)"
	install -m 755 "$(OUTPUT_BIN)" "$(INSTALL_PATH)"
	@echo "Installed $(INSTALL_PATH)"

uninstall:
	rm -f "$(INSTALL_PATH)"
	@echo "Removed $(INSTALL_PATH)"

clean:
	rm -rf "$(DERIVED_DATA)"
