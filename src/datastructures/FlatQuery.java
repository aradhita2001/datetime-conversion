package datastructures;

import java.util.Collection;
import java.util.List;
import java.util.UUID;
import java.util.stream.Collectors;

import enums.Status;

public class FlatQuery implements Comparable<FlatQuery> {
    private final UUID id = UUID.randomUUID();
    private final String tableName;
    private final String attributeName;
    private final String query;
    private final long conversionWeight;
    private volatile Status status = Status.NOT_STARTED;

    public FlatQuery(String tableName, String attributeName, String query, long conversionWeight) {
        this.tableName = tableName; 
        this.attributeName = attributeName;
        this.query = query;
        this.conversionWeight = conversionWeight;
    }

    public static List<FlatQuery> filterByStatus(Collection<FlatQuery> queries, Status status) {
        return queries.stream()
            .filter(query -> query.getStatus() == status)
            .collect(Collectors.toList());
    }

    @Override
    public int compareTo(FlatQuery other) {
        return Long.compare(conversionWeight, other.conversionWeight);
    }

    public String getTableName() {
        return tableName;
    }

    public UUID getId() {
        return id;
    }

    public String getAttributeName() {
        return attributeName;
    }

    public String getQuery() {
        return query;
    }

    public long getConversionWeight() {
        return conversionWeight;
    }

    public Status getStatus() {
        return status;
    }

    public void setStatus(Status status) {
        this.status = status;
    }

    @Override
    public String toString() {
        return "FlatQuery{" +
            "id=" + id +
            ", tableName='" + tableName + '\'' +
            ", attributeName='" + attributeName + '\'' +
            ", query='" + query + '\'' +
            ", conversionWeight=" + conversionWeight +
            ", status=" + status +
            '}';
    }
}