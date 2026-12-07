package dbhelp;

import java.io.IOException;
import java.io.InputStream;
import java.nio.charset.StandardCharsets;
import java.nio.file.Files;
import java.nio.file.Path;
import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Statement;
import java.util.ArrayList;
import java.util.List;
import java.util.Properties;

import datastructures.FlatQuery;

public final class GetQueries implements AutoCloseable {
    private static final Path QUERY_DIRECTORY = Path.of("temp", "sql");
    private static final Path CONNECTION_PROPERTIES = Path.of("src", "dbhelp", "db.properties");

    private final Connection connection;

    public GetQueries() throws SQLException, IOException {
        Properties properties = new Properties();
        try (InputStream input = Files.newInputStream(CONNECTION_PROPERTIES)) {
            properties.load(input);
        }
        this.connection = DriverManager.getConnection(properties.getProperty("jdbc.url"));
    }

    /**
     * Executes a SQL file from temp/sql and returns its query rows.
     */
    public List<FlatQuery> getQueries(String fileName) throws SQLException, IOException {
        String sql = Files.readString(QUERY_DIRECTORY.resolve(fileName), StandardCharsets.UTF_8);

        try (Statement statement = connection.createStatement();
             ResultSet resultSet = statement.executeQuery(sql)) {
            return readQueries(resultSet);
        }
    }

    private List<FlatQuery> readQueries(ResultSet resultSet) throws SQLException {
        List<FlatQuery> queries = new ArrayList<>();
        while (resultSet.next()) {
            queries.add(new FlatQuery(
                resultSet.getString("TableName"),
                resultSet.getString("AttributeName"),
                resultSet.getString("AlterStatement"),
                resultSet.getLong("ConversionWeight")
            ));
        }
        return queries;
    }

    @Override
    public void close() throws SQLException {
        connection.close();
    }
}
