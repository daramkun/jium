# Jium

Jium is a Ruby on Rails application for writing and sharing short works and novels.

## Development

This project uses `mise` for Ruby version management.

```sh
mise install
mise exec -- bundle install
mise exec -- bin/rails db:prepare
mise exec -- bin/rails test
mise exec -- bin/rails server -b 0.0.0.0 -p 3000
```

The development server should bind to all interfaces, not `127.0.0.1`:

```sh
mise exec -- bin/rails server -b 0.0.0.0 -p 3000
```

Then open:

```text
http://192.168.0.11:3000
```

If port 3000 is already in use, change the port:

```sh
mise exec -- bin/rails server -b 0.0.0.0 -p 3001
```

The default database is SQLite:

```sh
JIUM_DATABASE_ADAPTER=sqlite
JIUM_DATABASE_URL=sqlite3:storage/development.sqlite3
JIUM_IMAGE_STORAGE_PROVIDER=local
JIUM_REENCODE_IMAGES_TO_WEBP=false
JIUM_ADMIN_EMAILS=admin@example.com
```

PostgreSQL and MySQL can be selected through environment variables:

```sh
bundle config set --local with postgresql
JIUM_DATABASE_ADAPTER=postgresql
JIUM_DATABASE_URL=postgres://user:password@localhost:5432/jium
```

```sh
bundle config set --local with mysql
JIUM_DATABASE_ADAPTER=mysql2
JIUM_DATABASE_URL=mysql2://user:password@localhost:3306/jium
```

MySQL requires native client headers such as `libmariadb-dev` or `libmysqlclient-dev`.

Image uploads are stored under `storage/images` by default. The current S3, OAuth 2, and LDAP support is implemented as explicit service boundaries so operators can configure those integrations without changing the app-level contracts.
