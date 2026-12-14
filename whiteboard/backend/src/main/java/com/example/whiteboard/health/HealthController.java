package com.example.whiteboard.health;

import java.util.Map;

import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

/**
 * Phase 0 smoke test: proves React -> Spring Boot -> PostgreSQL -> Flyway are all connected.
 * Open http://localhost:8080/api/health directly, or see it on the React page.
 */
@RestController
@RequestMapping("/api")
public class HealthController {

    private final JdbcTemplate jdbc;

    public HealthController(JdbcTemplate jdbc) {
        this.jdbc = jdbc;
    }

    @GetMapping("/health")
    public Map<String, Object> health() {
        String postgres = jdbc.queryForObject("SHOW server_version", String.class);
        Integer tables = jdbc.queryForObject(
                """
                SELECT count(*) FROM information_schema.tables
                WHERE table_schema = 'public' AND table_name <> 'flyway_schema_history'
                """,
                Integer.class);

        return Map.of(
                "status", "ok",
                "database", "up",
                "postgres", "PostgreSQL " + (postgres == null ? "?" : postgres.split(" ")[0]),
                "tables", tables == null ? 0 : tables);
    }
}
