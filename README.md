# Rails Template

A Docker-based Ruby on Rails (edge) development template.

## Clone the Repository

```sh
git clone https://github.com/quovai/rails-template.git
cd rails-template
```

## Build the Container

Docker:

```sh
docker-compose build
```

Makefile:

```sh
make build
```

## Generate the Rails App (first time only)

Docker:

```sh
docker-compose run --rm rails-app bash -c "rails new . --force --name=app --database=sqlite3 --skip-bundle && sed -i 's|^gem \"rails\".*|gem \"rails\", github: \"rails/rails\", branch: \"main\"|' Gemfile && bundle install"
```

Makefile:

```sh
make setup
```

## Run the Application

Docker:

```sh
docker-compose up
```

Makefile:

```sh
make run
```

Visit http://localhost:3000 in your browser.

## Open the Rails Console

Docker:

```sh
docker-compose run --rm rails-app bin/rails console
```

Makefile:

```sh
make console
```

## Open an Interactive Shell

Docker:

```sh
docker-compose run --rm rails-app bash
```

Makefile:

```sh
make shell
```

## Modify the Code

Edit files in `app/` on your host machine. The changes will be reflected immediately in the running container (no rebuild needed thanks to volume mounting).

## Add Gems

Add your dependencies to `Gemfile`:

```ruby
gem "devise"
gem "sidekiq"
```

Then rebuild the container:

Docker:

```sh
docker-compose build
```

Makefile:

```sh
make build
```

## Clean Up

Docker:

```sh
docker-compose down --rmi local -v
```

Makefile:

```sh
make clean
```

## Develop the Application

- Edit files in `app/` for models, views, and controllers
- Edit `config/routes.rb` for routing
- Run `make console` for the Rails console
- Run `make shell` for an interactive shell
