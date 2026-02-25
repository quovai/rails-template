.PHONY: build setup run console shell clean

# Build the Docker image (rebuilds if Gemfile changed)
build:
	docker-compose build

# Generate a new Rails app (run once after cloning)
setup:
	docker-compose run --rm rails-app bash -c "\
		bundle install && \
		bundle exec rails new . --force --name=app --database=sqlite3 --skip-bundle && \
		sed -i 's|^gem \"rails\".*|gem \"rails\", github: \"rails/rails\", branch: \"main\"|' Gemfile && \
		bundle install"

# Start the Rails server (available at http://localhost:3000)
run:
	docker-compose up

# Open the Rails console
console:
	docker-compose run --rm rails-app bin/rails console

# Open an interactive shell in the container
shell:
	docker-compose run --rm rails-app bash

# Clean up containers and images
clean:
	docker-compose down --rmi local -v
