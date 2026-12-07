package runnable;

import java.io.IOException;
import java.sql.SQLException;

import coordinator.CoordinatorSequence;
import datastructures.FlatQuery;
import dbhelp.AlterQueries;
import enums.Status;

public class WorkerSequence implements Runnable {

    private int id;
    private final CoordinatorSequence coordinator;

    public WorkerSequence(int id, CoordinatorSequence coordinator) {
        this.id = id;
        this.coordinator=coordinator;
    }

    @Override
    public void run() {
        int count = 0;

        try (AlterQueries alterQueries = new AlterQueries()) {
            FlatQuery flatQuery;
            while ((flatQuery = coordinator.claimnext()) != null) {
                count++;
                try {
                    System.out.println("Table name - " + flatQuery.getTableName() + " column - " + flatQuery.getAttributeName() + " started by Worker - " + this.id);
                    alterQueries.runAlterQuery(flatQuery.getQuery());
                    coordinator.complete(flatQuery);
                    System.out.println("Table name - " + flatQuery.getTableName() + " column - " + flatQuery.getAttributeName() + " completed by Worker - " + this.id);
                } catch (SQLException e) {
                    flatQuery.setStatus(Status.FAILED);
                    throw new IllegalStateException(
                        "Worker " + id + " failed to execute query " + flatQuery.getId(), e);
                }
            } // end of while loop
            
        } catch (IOException | SQLException e) {
            throw new IllegalStateException("Worker " + id + " could not use the database connection", e);
        }

        System.out.println("Worker " + id + " ran " + count + " times.");
    }
    
}
