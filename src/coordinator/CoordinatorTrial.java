package coordinator;

import java.util.Arrays;

enum Status { NOT_STARTED, INITIATED, COMPLETED }


public class CoordinatorTrial{

    private  Status[] status;

    public CoordinatorTrial(int length){
        status = new Status[length];
        Arrays.fill(status, Status.NOT_STARTED);
    }

    synchronized public  int claimnext() {

        for (int i = 0; i < status.length; i++) {
            if(status[i] == Status.NOT_STARTED) {
                status[i] = Status.INITIATED;
                return  i;
            }
        }
        return -1;
    }


    synchronized public void complete(int index) {
        status[index] = Status.COMPLETED;
    }

    synchronized public void printStatus() {

        System.out.println(Status.NOT_STARTED + " : " + 
            Arrays.stream(status).filter(s-> s==Status.NOT_STARTED).count());
        System.out.println(Status.INITIATED + " : " + 
            Arrays.stream(status).filter(s-> s==Status.INITIATED).count());
        System.out.println(Status.COMPLETED + " : " + 
            Arrays.stream(status).filter(s-> s==Status.COMPLETED).count());
    }
    
}
