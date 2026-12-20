package com.amansi.testsupport;

import org.flywaydb.core.Flyway;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.jdbc.datasource.DataSourceTransactionManager;
import org.springframework.jdbc.datasource.DriverManagerDataSource;
import org.springframework.transaction.support.TransactionTemplate;
import org.testcontainers.containers.PostgreSQLContainer;

import java.util.ArrayList;
import java.util.LinkedHashSet;
import java.util.List;
import java.util.Set;

public final class TestDatabase {

    private static final String SNAPSHOT_SCHEMA = "test_seed_snapshot";
    private static final String FLYWAY_HISTORY = "public.flyway_schema_history";

    private final JdbcTemplate jdbc;
    private final TransactionTemplate transaction;
    private final List<String> applicationTables;
    private final List<SeededTable> seededTables;

    private TestDatabase(
            JdbcTemplate jdbc, TransactionTemplate transaction, List<String> applicationTables,
            List<SeededTable> seededTables) {
        this.jdbc = jdbc;
        this.transaction = transaction;
        this.applicationTables = applicationTables;
        this.seededTables = seededTables;
    }

    public static void reset() {
        SharedContainers.database().truncateAndRestoreSeeds();
    }

    static TestDatabase migrate(PostgreSQLContainer<?> postgres) {
        var dataSource = new DriverManagerDataSource(postgres.getJdbcUrl(), "postgres", "postgres");
        var jdbc = new JdbcTemplate(dataSource);
        var tablesBeforeMigration = tables(jdbc);

        Flyway.configure()
            .dataSource(dataSource)
            .schemas("public")
            .load()
            .migrate();

        var applicationTables = new ArrayList<>(tables(jdbc));
        applicationTables.removeAll(tablesBeforeMigration);
        applicationTables.remove(FLYWAY_HISTORY);

        jdbc.execute("create schema " + SNAPSHOT_SCHEMA);
        var seededTables = new ArrayList<SeededTable>();
        for (String table : applicationTables) {
            if (Boolean.TRUE.equals(jdbc.queryForObject("select exists (select 1 from " + table + ")", Boolean.class))) {
                var seeded = new SeededTable(table, SNAPSHOT_SCHEMA + "." + table.replace('.', '_'),
                    String.join(", ", insertableColumns(jdbc, table)));
                jdbc.execute("create table " + seeded.snapshot() + " as table " + table);
                seededTables.add(seeded);
            }
        }

        var transaction = new TransactionTemplate(new DataSourceTransactionManager(dataSource));
        return new TestDatabase(jdbc, transaction, List.copyOf(applicationTables), List.copyOf(seededTables));
    }

    private void truncateAndRestoreSeeds() {
        DeadlockRetry.run(this::truncateAndRestoreSeedsOnce);
    }

    private void truncateAndRestoreSeedsOnce() {
        transaction.executeWithoutResult(status -> {
            jdbc.execute("set local session_replication_role = replica");
            jdbc.execute("truncate table " + String.join(", ", applicationTables));
            for (SeededTable seeded : seededTables) {
                jdbc.execute("insert into " + seeded.table() + " (" + seeded.columns() + ") select "
                    + seeded.columns() + " from " + seeded.snapshot());
            }
        });
    }

    private static Set<String> tables(JdbcTemplate jdbc) {
        return new LinkedHashSet<>(jdbc.queryForList("""
            select table_schema || '.' || table_name
            from information_schema.tables
            where table_type = 'BASE TABLE'
              and table_schema not in ('pg_catalog', 'information_schema')
            order by table_schema, table_name
            """, String.class));
    }

    private static List<String> insertableColumns(JdbcTemplate jdbc, String table) {
        var parts = table.split("\\.");
        return jdbc.queryForList("""
            select column_name
            from information_schema.columns
            where table_schema = ? and table_name = ? and is_generated = 'NEVER'
            order by ordinal_position
            """, String.class, parts[0], parts[1]);
    }

    private record SeededTable(String table, String snapshot, String columns) {
    }
}
