APP := build/PaperScreen.app
VERSION ?= dev
BUNDLE_ID := com.santiagohervella.paper-screen
INSTALL_DIR := /Applications

.PHONY: app install uninstall stop textures release clean

app:
	swift build -c release
	rm -rf $(APP)
	mkdir -p $(APP)/Contents/MacOS $(APP)/Contents/Resources/Textures
	cp .build/release/PaperScreen $(APP)/Contents/MacOS/
	cp Resources/Info.plist $(APP)/Contents/
	cp textures/rendered/*.png $(APP)/Contents/Resources/Textures/
	plutil -replace CFBundleShortVersionString -string "$(VERSION)" $(APP)/Contents/Info.plist
	codesign --force --sign - --identifier $(BUNDLE_ID) $(APP)

textures:
	scripts/render-textures.py

stop:
	@pkill -x PaperScreen || true
	@while pgrep -x PaperScreen >/dev/null; do sleep 0.1; done

install: app stop
	rm -rf "$(INSTALL_DIR)/PaperScreen.app"
	cp -R $(APP) "$(INSTALL_DIR)/"
	open "$(INSTALL_DIR)/PaperScreen.app"

uninstall: stop
	rm -rf "$(INSTALL_DIR)/PaperScreen.app"

release:
	@test "$(VERSION)" != dev || { echo "usage: make release VERSION=x.y"; exit 1; }
	$(MAKE) app VERSION=$(VERSION)
	ditto -c -k --norsrc --keepParent $(APP) build/PaperScreen.zip
	GH_TOKEN=$$(gh auth token --user santiagohervella) gh release create v$(VERSION) \
		--repo santiagohervella/paper-screen --title "v$(VERSION)" --generate-notes \
		build/PaperScreen.zip
	scripts/update-cask.sh $(VERSION) build/PaperScreen.zip

clean:
	rm -rf build .build
