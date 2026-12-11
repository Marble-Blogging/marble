.PHONY: deps config build run test clear run-clean

deps:
	@echo "Installing dependencies..."
	@shards install

config:
	@echo "Configuring the project..."
	@cp configs/config.example.yaml configs/config.yaml

clear:
	@echo "Clearing build artifacts..."
	@rm -rf bin
	@crystal clear_cache

build:
	@echo "Building the project..."
	@mkdir -p bin
	@crystal build src/apps/server/main.cr -o bin/server

run: build
	@echo "Running the server..."
	@./bin/server --config=configs/config.yaml

run-clean: clear build
	@echo "Running the server after cleaning..."
	@./bin/server --config=configs/config.yaml

test:
	@echo "Running specs..."
	@crystal spec -v
	@bash spec/release/build.sh
	@bash spec/release/publish.sh

RELEASE_TARGETS := release_x86_64_linux release_arm64_linux release_arm64_macos \
                   release_x86_64_windows release_arm64_windows

.PHONY: release $(RELEASE_TARGETS)
release: $(RELEASE_TARGETS)

$(RELEASE_TARGETS):
	@bash scripts/release.sh $(@:release_%=%)
