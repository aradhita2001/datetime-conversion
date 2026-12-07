import java.util.List;

import coordinator.CoordinatorSequence;
import datastructures.FlatQuery;
import dbhelp.GetQueries;
import runnable.WorkerSequence;

public class AppSequence {

    public static void main(String[] args) throws Exception {

        int workerCount = 6;
        
        GetQueries getQuery = new GetQueries();
        List<FlatQuery> queries = getQuery.getQueries("updated-reverse.sql");
        getQuery.close();

        CoordinatorSequence coordinator = new CoordinatorSequence(queries);
        
        ThreadGroup tGroup = new ThreadGroup("workers");
        Thread[] threads = new Thread[workerCount];

        for (int i = 0; i < workerCount; i++) {
            threads[i] = new Thread(tGroup, new WorkerSequence(i+1, coordinator));
            threads[i].start();
        }

        for (Thread t : threads) t.join();

        coordinator.printStatus();

    }
    



}
