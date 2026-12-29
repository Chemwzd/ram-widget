.PHONY: build install uninstall preview clean

APP_NAME := RAMWidget.app
PLIST_LABEL := io.github.chemwzd.ram-widget
PLIST_PATH := $(HOME)/Library/LaunchAgents/$(PLIST_LABEL).plist

build:
	@./scripts/build.sh

install:
	@./scripts/build.sh --install

uninstall:
	@launchctl bootout gui/$$(id -u)/$(PLIST_LABEL) 2>/dev/null || true
	@rm -f "$(PLIST_PATH)"
	@killall RAMWidget 2>/dev/null || true
	@rm -rf "$(HOME)/Applications/$(APP_NAME)"
	@echo "==> Uninstalled $(APP_NAME)"

preview: build
	@./build/$(APP_NAME)/Contents/MacOS/RAMWidget --lang en --render-preview assets/preview.png
	@./build/$(APP_NAME)/Contents/MacOS/RAMWidget --lang en --render-preview-expanded assets/preview-expanded.png
	@./build/$(APP_NAME)/Contents/MacOS/RAMWidget --lang zh --render-preview assets/preview-zh.png
	@./build/$(APP_NAME)/Contents/MacOS/RAMWidget --lang zh --render-preview-expanded assets/preview-expanded-zh.png
	@echo "==> Rendered EN and ZH preview assets"

clean:
	@rm -rf build
