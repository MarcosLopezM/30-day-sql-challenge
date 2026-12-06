# Configuring the environment

I am using Arch (btw) so if you are reading this, look up the equivalent
commands for your distribution.

## PostgreSQL

### Installing and configuring PostgreSQL

Update the system and install PostgreSQL:

```bash
sudo pacman -Syu postgresql
```

Initialize the database cluster by switching to the `postgres` user and
setting up the data directory.

```bash
sudo -iu postgres initdb -D /var/lib/postgres/data
```

![Initialize database cluster](../assets/guides/day-01/initialize.database.cluster.jpg)

Start and enable the PostgreSQL service:

```bash
sudo systemctl enable --now postgresql
```

> [!TIP]
> Verify that the service is running with `systemctl is-active postgresql`

Next, switch to the `postgres` user and create a new database role using
`createuser`. Naming it the same as your Linux username lets you access the
PostgreSQL shell without specifying a user each time.

```bash
sudo -iu postgres createuser --interactive
```

> [!TIP]
> You can check your Linux username with `whoami`.

Verify the new role and its permissions with `\du`:

```bash
sudo -iu postgres psql -c "\du"
```

#### Creating database

Because the PostgreSQL role matches your Linux username, you can create the database
directly with `createdb`:

```bash
createdb sql_challenge
```

Set a password for your PostgreSQL user (needed for tools like DBeaver to
connect over TCP/IP):

```bash
psql -d sql_challenge -c "\password"
```

## DBeaver

Create a new PostgreSQL connection in DBeaver witht the following settings:

- **Host:** `localhost`
- **Port:** `5432`
- **Database:** `sql_challenge`
- **Username:** Your Linux username
- **Password:** The password you set above

<p float="middle">
  <img src="../assets/guides/day-01/create.db.connection.jpg" width="100" />
  <img src="../assets/guides/day-01/db.connection.user.password.jpg" width="100" />
</p>

Next, create and populate the tables by running the
`day-01/setup.sql`. Open the file in DBeaver, link it to the `sql_challenge`
connection and execute the script.

![Executing script to create and populate
table](../assets/guides/day-01/populating.db.day1.jpg)

To verify everything worked, open a new SQL editor and run:

```sql
SELECT * FROM employees;
```

![Verifying table creatrion](../assets/guides/day-01/running.query.day1.jpg)

## Introduction to SQL

List all tables in the `public` schema:

```sql
SELECT table_name
FROM information_schema.tables
WHERE table_schema = 'public'
```

The `information_schema` is a catalogue that describes the structure of a database
(tables, columns and data types).

> [!TIP]
> Exploring `information_schema` is a quick way to understand the data a team
> is working with.

Inspect columns and data types of a specific table:

```sql
SELECT column_name, data_type
FROM information_schema.columns
WHERE table_name = 'employees'
```

Count the number of rows in a table:

```sql
SELECT count(*) AS total_employees
FROM employees
```

> [!TIP]
> Use clear, descriptive column aliases so a non-technical reader can immediately
> understand what the numbers represent.

Count the number of columns in a table:

```sql
SELECT count(*) AS total_columns
FROM information_schema.columns
WHERE table_name = 'employees'
```
