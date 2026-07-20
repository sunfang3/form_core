# Form Core

Form Core is a Rails engine for storing form definitions and turning them into
typed, validated virtual models at runtime.

This branch is intentionally current-only. It targets Ruby 4 and Rails 8 and
does not preserve compatibility with earlier releases.

## Requirements

- Ruby 4.0.5
- Rails 8.1.3
- ActiveEntity 8.1.0

## Local development

Keep Form Core and ActiveEntity next to each other:

```text
investigations/
├── activeentity/
└── form_core/
```

Then prepare and run the bundled demo application:

```sh
bundle install
test/dummy/bin/setup
bin/rails server
```

Open <http://localhost:3000>. The demo can create forms, edit fields, preview
the generated form, and build a random form containing the full field catalog.

Run the test suite with:

```sh
bundle exec rake test
```

## Installation in a local Rails application

Until the 8.1 gems are published, reference both repositories from the
application's Gemfile:

```ruby
gem "activeentity", path: "../activeentity", require: "active_entity/railtie"
gem "form_core", path: "../form_core"
```

Install dependencies and copy the engine migrations:

```sh
bundle install
bin/rails form_core:install:migrations
bin/rails db:migrate
```

The engine supplies the reusable field concern and coders. The bundled demo is
the reference implementation for the form, section, field subclasses, field
options, validations, controllers, and views needed by a host application.

At runtime a persisted form is converted into an ActiveEntity class:

```ruby
virtual_model = form.to_virtual_model(model_name: "RegistrationForm")
registration = virtual_model.new(full_name: "Ruby")

registration.valid?
registration.serializable_hash
```

## Testing both repositories

```sh
(cd ../activeentity && bundle exec rake test)
bundle exec rake test
```

## License

Form Core is available under the [MIT License](https://opensource.org/licenses/MIT).
