This environment uses the generic RDS module that supports **any engine** (PostgreSQL, MariaDB, MySQL, etc.)
To switch between engines, you only need to modify the `.tfvars` file.

In `.tfvars`, update:

For MariaDB:
engine         = "mariadb"
engine_version = "10.11.10"
port           = 3306

For PostgreSQL:
engine         = "postgres"
engine_version = "16.4"
port           = 5432
