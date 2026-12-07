package runnable;

import java.util.Random;

import coordinator.CoordinatorTrial;

public class WorkerTrial implements Runnable {

    private int id;
    private final CoordinatorTrial coordinator;
    private int[] array;
    private Random randomNumberGenerator;

    public WorkerTrial(int id, CoordinatorTrial coordinator, int[] array) {
        this.id = id;
        this.coordinator=coordinator;
        this.array = array;
        this.randomNumberGenerator = new Random();
    }

    @Override
    public void run() {

        int index = -1;
        int count = 0;

        while ( (index = coordinator.claimnext()) != -1){
            count++;
            array[index] = id;
            System.out.println("working on index - " + index+ ", id - " + id );
            try {
                Thread.sleep(randomNumberGenerator.nextInt(1000, 10000));
            } catch (Exception e) {
                System.out.println(index + " , " +  id);
                e.printStackTrace();
            }
            coordinator.complete(index);
        }

        System.out.println("Worker " + id + " ran " + count + "times.");
    }
    
}
