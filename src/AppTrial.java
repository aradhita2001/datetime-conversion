import java.util.Arrays;

import coordinator.CoordinatorTrial;
import runnable.WorkerTrial;

public class AppTrial {
    public static void main(String[] args) throws Exception {

        int[] array = new int[1000];
        int workerCount = 9;
        CoordinatorTrial coordinator = new CoordinatorTrial(array.length);

        ThreadGroup tGroup = new ThreadGroup("workers");
        Thread[] threads = new Thread[workerCount];

        for (int i = 0; i < workerCount; i++) {
            threads[i] = new Thread(tGroup, new WorkerTrial(i+1, coordinator, array));
            threads[i].start();
        }

        for (Thread t : threads) t.join();

        coordinator.printStatus();


        for (int i = 0; i < 10; i++) {
            int j = i;
            System.out.println(i + " : " + 
            Arrays.stream(array).filter(s-> s==j).count());
        }
    }
}
