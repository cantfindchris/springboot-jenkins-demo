package springboot_jenkins_demo;

import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RestController;
import org.springframework.jdbc.core.JdbcTemplate;

@RestController
public class HelloController {

    private final JdbcTemplate jdbcTemplate;

    public HelloController(JdbcTemplate jdbcTemplate) {
        this.jdbcTemplate = jdbcTemplate;
    }

    @GetMapping("/")
    public String hello() {
        return "Hello World from Kubernetes!";
    }

    @GetMapping("/db")
    public String database() {
        String db = jdbcTemplate.queryForObject(
            "SELECT DATABASE()", String.class
        );

        return "MySQL connection successful! Database: " + db;
    }
}
