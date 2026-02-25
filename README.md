# Rails Template

A Docker-based Ruby on Rails (edge) development template. Use it to bootstrap new web apps or command-line tools without installing Ruby on your host machine.

**Stack:** Ruby 3.4, Rails edge (main branch), SQLite3, Puma, Hotwire (Turbo + Stimulus), Propshaft, Kamal, Thruster.

## Prerequisites

- [Docker](https://docs.docker.com/get-docker/) and Docker Compose

No local Ruby installation required.

## Quick Start

```sh
git clone https://github.com/quovai/rails-template.git my-app
cd my-app
make build
make run
```

Visit http://localhost:3000.

## Commands

| Command        | Description                              |
|----------------|------------------------------------------|
| `make build`   | Build the Docker image                   |
| `make setup`   | Generate the Rails app (first time only) |
| `make run`     | Start the Rails server                   |
| `make console` | Open the Rails console                   |
| `make shell`   | Open a bash shell in the container       |
| `make clean`   | Remove containers, images, and volumes   |

All commands have Docker equivalents (see the [Makefile](Makefile)).

## Development

Edit files in `app/` on your host machine. Changes are reflected immediately in the running container thanks to volume mounting — no rebuild needed.

To add gems, edit `Gemfile` and run `make build`.

## CI

GitHub Actions runs on every push and PR:

- **brakeman** — static security analysis
- **bundler-audit** — gem vulnerability scanning
- **importmap audit** — JS dependency scanning
- **rubocop** — code style linting
- **tests** — unit and system tests

---

## Using This Template to Create a New App

### Option A: GitHub "Use this template"

1. On GitHub, click **"Use this template" → "Create a new repository"**
2. Name your repository and clone it:

```sh
git clone https://github.com/YOUR_USER/my-new-app.git
cd my-new-app
```

3. Build and generate the Rails app:

```sh
make build
make setup
```

4. Rename the app module (optional):

```sh
# Inside the container
make shell
# Then:
sed -i 's/module App/module MyNewApp/' config/application.rb
```

5. Remove the template's git history and start fresh (optional):

```sh
rm -rf .git
git init
git add -A
git commit -m "Initial commit"
```

### Option B: Clone and disconnect

```sh
git clone https://github.com/quovai/rails-template.git my-new-app
cd my-new-app
rm -rf .git
git init
make build
make setup
git add -A
git commit -m "Initial commit"
```

### After Setup

The app is ready to develop. Key files to customize:

| File                       | Purpose                          |
|----------------------------|----------------------------------|
| `config/application.rb`    | App module name, global config   |
| `config/database.yml`      | Database configuration           |
| `config/routes.rb`         | URL routing                      |
| `Gemfile`                  | Ruby dependencies                |
| `app/controllers/`         | Controllers                      |
| `app/models/`              | Models                           |
| `app/views/`               | Views                            |

Generate scaffolds, models, and controllers with:

```sh
make shell
bin/rails generate scaffold Post title:string body:text
bin/rails db:migrate
```

### Credentials

Rails stores secrets in `config/credentials.yml.enc`, encrypted with `config/master.key`.

- `master.key` is git-ignored — never commit it
- To edit credentials: `make shell`, then `EDITOR=vi bin/rails credentials:edit`
- For production deployment, set `RAILS_MASTER_KEY` as an environment variable

---

## Using This Template for CLI / Single-Command Apps

Rails is not only for the web. You can use this template to build command-line tools, data processing scripts, background jobs, and one-off tasks — with full access to Active Record, Active Job, Active Storage, and the rest of the Rails ecosystem.

### Rake Tasks (simplest approach)

Create a file in `lib/tasks/`:

```ruby
# lib/tasks/greet.rake
desc "Greet a user by name"
task greet: :environment do
  name = ENV.fetch("NAME", "World")
  puts "Hello, #{name}!"
end
```

Run it:

```sh
docker-compose run --rm rails-app bin/rails greet NAME=Alice
```

Rake tasks have full access to models, database, and the Rails environment.

### Rails Runner (inline scripts)

Run a Ruby expression with the full Rails environment loaded:

```sh
docker-compose run --rm rails-app bin/rails runner "puts Rails.env"
docker-compose run --rm rails-app bin/rails runner "User.find_each { |u| puts u.email }"
```

Or run a script file:

```sh
docker-compose run --rm rails-app bin/rails runner script/import_data.rb
```

### Custom Rails Commands

For more structured CLI tools, create a custom Rails command:

```ruby
# lib/commands/export_command.rb
class ExportCommand < Rails::Command::Base
  desc "export", "Export data to CSV"

  def perform(format = "csv")
    boot_application!
    puts "Exporting in #{format} format..."
    # Your logic here, with full access to models and Rails
  end
end
```

Run it:

```sh
docker-compose run --rm rails-app bin/rails app:export csv
```

### Standalone Ruby Scripts

For scripts that don't need Rails, place them in `script/` and run directly:

```ruby
# script/hello.rb
puts "Hello from a standalone script!"
```

```sh
docker-compose run --rm rails-app ruby script/hello.rb
```

### Headless / No-Web Setup

If you don't need the web server at all, you can:

1. **Skip web gems** — remove `turbo-rails`, `stimulus-rails`, `importmap-rails`, `propshaft` from `Gemfile`
2. **Skip Action Cable and Action Mailbox** — in `config/application.rb`, replace `require "rails/all"` with only the frameworks you need:

```ruby
require "active_record/railtie"
require "active_job/railtie"
require "active_storage/engine"
require "action_controller/railtie"  # needed for Rails runner
```

3. **Use `make shell`** as your primary entry point instead of `make run`

### Adding to Makefile

Add convenience targets for your CLI commands:

```makefile
# Run a custom task
mytask:
	docker-compose run --rm rails-app bin/rails my_task

# Run a script
import:
	docker-compose run --rm rails-app bin/rails runner script/import.rb
```
