package dbhelp;

import java.io.IOException;
import java.io.InputStream;
import java.nio.file.Files;
import java.nio.file.Path;
import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.SQLException;
import java.sql.Statement;
import java.util.Properties;

public final class AlterQueries implements AutoCloseable {
    private static final Path CONNECTION_PROPERTIES = Path.of("src", "dbhelp", "db.properties");

    private final Connection connection;

    public AlterQueries() throws IOException, SQLException {
        Properties properties = new Properties();
        try (InputStream input = Files.newInputStream(CONNECTION_PROPERTIES)) {
            properties.load(input);
        }
        connection = DriverManager.getConnection(properties.getProperty("jdbc.url"));
    }

    public void runAlterQuery(String query) throws SQLException {
        try (Statement statement = connection.createStatement()) {
            statement.execute(query);
        }
    }

    @Override
    public void close() throws SQLException {
        connection.close();
    }
}
