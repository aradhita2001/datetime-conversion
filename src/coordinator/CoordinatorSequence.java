package coordinator;

import java.util.List;
import java.util.UUID;

import datastructures.FlatQuery;
import enums.Status;

public class CoordinatorSequence {

    private List<FlatQuery> queries;

    public CoordinatorSequence(List<FlatQuery> queries){
        this.queries = queries;
    }

    synchronized public  FlatQuery claimnext() {

        for (FlatQuery flatQuery : queries) {
            if(flatQuery.getStatus() == Status.NOT_STARTED) {
                flatQuery.setStatus(Status.INITIATED);
                return  flatQuery;
            }
        }
        return null;
    }


    synchronized public void complete(FlatQuery flatQuery) {
        UUID id = flatQuery.getId();
        queries.forEach(query -> {
            if (id.equals(query.getId())) {
                query.setStatus(Status.COMPLETED);
                return;
            }
        });
    }

    synchronized public void printStatus() {

        System.out.println(Status.NOT_STARTED + " : " + 
            FlatQuery.filterByStatus(queries, Status.NOT_STARTED).size());
        System.out.println(Status.INITIATED + " : " + 
            FlatQuery.filterByStatus(queries, Status.INITIATED).size());
        System.out.println(Status.COMPLETED + " : " + 
            FlatQuery.filterByStatus(queries, Status.COMPLETED).size());
    }
}
