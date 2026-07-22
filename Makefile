APP_NAME = ToniPad
BUILD_DIR = .build
RELEASE_DIR = $(BUILD_DIR)/release
APP_BUNDLE = $(BUILD_DIR)/$(APP_NAME).app
SWIFT = xcrun swift
ASSETS_SRC = Sources/ToniPad/Assets.xcassets
PARTIAL_PLIST = $(BUILD_DIR)/asset-generated-info.plist

.PHONY: build clean run bundle test all

all: bundle

test:
	$(SWIFT) test

build:
	$(SWIFT) build -c release

clean:
	$(SWIFT) package clean
	rm -rf $(APP_BUNDLE) $(PARTIAL_PLIST)

run: build
	./$(RELEASE_DIR)/$(APP_NAME)

bundle: build
	@echo "Creating $(APP_NAME).app bundle..."
	@mkdir -p $(APP_BUNDLE)/Contents/MacOS
	@mkdir -p $(APP_BUNDLE)/Contents/Resources
	@cp $(RELEASE_DIR)/$(APP_NAME) $(APP_BUNDLE)/Contents/MacOS/
	@cp Info.plist $(APP_BUNDLE)/Contents/
	@if [ -d "$(ASSETS_SRC)" ]; then \
		xcrun actool --compile $(APP_BUNDLE)/Contents/Resources \
			--platform macosx \
			--minimum-deployment-target 13.0 \
			--app-icon AppIcon \
			--output-partial-info-plist $(PARTIAL_PLIST) \
			--output-format human-readable-text \
			$(ASSETS_SRC); \
	fi
	@echo "Done! App bundle at: $(APP_BUNDLE)"
	@echo "Run with: open $(APP_BUNDLE)"
