package demo.baby;

import jakarta.annotation.PreDestroy;
import jakarta.enterprise.context.ApplicationScoped;
import java.nio.ByteBuffer;
import java.nio.ByteOrder;
import java.util.Map;
import java.util.function.Consumer;
import java.util.concurrent.locks.ReentrantLock;

/** Where the million Babies stand. It keeps their time and makes the pictures for the page. */
@ApplicationScoped
public class Room {

    /** What the GPU may spend on one picture, in ms. */
    private static final double PATIENCE = 13.5;
    private static final int HEAD = 64; // numbers before the pixels

    /**
     * What the page wants to see. @param x,y the middle, in dots from the corner of the wall @param scale dots for each pixel @param speed 1 is as fast as in 1948 @param still if the eye does not move @param program for the chosen machine, or null @param step this many instructions now, also when the speed is 0
     */
    public record Look(double x, double y, double scale, int width, int height, double speed, boolean still, double others, int chosen, int again, boolean camera, int[] program, int step) {
    }

    private final ReentrantLock gpu = new ReentrantLock(true);
    private volatile Machines machines;
    private volatile String trouble;
    private volatile boolean closed;
    private long last;
    private double due, most = 50; // instructions for one picture

    private volatile Map<String, Double> kernels = Map.of();
    private volatile long wanted = System.nanoTime() - 10_000_000_000L;
    private long measured = wanted;
    private volatile byte[] camera, seen;
    private volatile int[] next; // a program for the machine that people look at

    // the story
    private static final double SPEND = 8; // ms of each picture for the machines that tell it
    private Teller teller;
    private volatile Object listener; // who hears the story, or null
    private volatile Thread tale;
    private Crowd.Job job; // waits until there is time for it
    private double ready; // instructions that the machines may still do

    void open() {
        Thread.ofPlatform().daemon().name("babies").start(() -> {
            gpu.lock();
            try {
                if (closed) {
                    return;
                }
                var all = new Machines();
                warm(all);
                machines = all;
            } catch (Throwable e) { // without a GPU there is nothing to see, so the page says why
                trouble = "The GPU does not start: " + e.getMessage();
                org.jboss.logging.Logger.getLogger("Baby1948").error(trouble, e);
            } finally {
                gpu.unlock();
            }
        });
    }

    String doing() {
        return trouble != null ? trouble : machines == null ? "Switching on a million machines" : null;
    }

    /** Lets the Babies run until now, and draws them. */
    byte[] picture(Look look) {
        gpu.lock();
        try {
            if (closed) {
                return new byte[0];
            }
            long now = System.nanoTime();
            double passed = Math.min(0.1, (now - last) / 1e9);
            last = now;
            due = look.speed > 0 ? due + passed * look.speed / Baby.SECONDS : 0;
            int steps = (int) Math.min(due, most);
            due = Math.min(due - steps, 1); // what it cannot do is lost, the page says how fast it really is

            if (look.step > 0) {
                steps = Math.min(look.step, 100);
            }

            int wide = Math.clamp(look.width, 64, Wall.WIDEST) / 4 * 4, high = Math.clamp(look.height, 64, Wall.HIGHEST) / 4 * 4;
            double scale = Math.clamp(look.scale, 0.005, 200);
            int x = (int) Math.floor(look.x / Wall.PITCH), y = (int) Math.floor(look.y / Wall.PITCH);
            machines.orders.set(Wall.CHOSEN, Math.clamp(look.chosen, 0, Wall.MANY - 1));
            machines.look(x, y, look.x - x * Wall.PITCH, look.y - y * Wall.PITCH, scale, wide, high, look.still ? 0.55 : 0, Math.clamp(look.others, 0, 1));
            byte[] fresh = camera;
            if (look.camera && fresh != null && fresh != seen) {
                seen = fresh;
                machines.show(fresh);
            }
            boolean story = listener != null;
            machines.orders.set(Wall.PAUSE, story ? Integer.MAX_VALUE : 24);
            machines.orders.set(Wall.SHOWS, story ? Wall.NOTHING : look.camera && fresh != null ? Wall.PICTURE : Wall.ITSELF);
            var program = look.program != null && look.program.length == Wall.LINES ? look.program : next;
            if (story) {
                steps = 0; // they only run when there is something to calculate
            } else if (program != null) {
                next = null;
                for (int n = 0; n < Wall.LINES; n++) {
                    machines.own.set(n, program[n]);
                }
                machines.orders.set(Wall.AGAIN, Math.clamp(look.chosen, 0, Wall.MANY - 1));
                machines.orders.set(Wall.WITH, 0);
            } else if (look.again > 1) {
                machines.orders.set(Wall.AGAIN, Math.clamp(look.chosen, 0, Wall.MANY - 1));
                machines.orders.set(Wall.WITH, Math.min(look.again, 1 << 20));
            }
            long begin = System.nanoTime();
            boolean measure = begin - wanted < 3_000_000_000L && begin - measured > 4_000_000_000L; // it takes a little time, so only now and then, and only while somebody looks
            double telling = story ? calculate(begin, passed * look.speed / Baby.SECONDS, look.speed > 1000, measure) : 0;
            if (measure) {
                measured = begin;
                var times = new java.util.HashMap<>(Meter.read(machines.measured(steps)));
                if (story) {
                    times.put("story", telling);
                }
                kernels = times;
            } else {
                machines.run(steps);
            }
            double ms = (System.nanoTime() - begin) / 1e6;
            if (!story && (ms > PATIENCE || due >= 1)) { // too slow, or there was more to do
                most = Math.clamp(most * (ms > PATIENCE ? 0.93 : 1.03), 30, 4000);
            }

            var head = ByteBuffer.allocate(4 * HEAD + wide * high).order(ByteOrder.LITTLE_ENDIAN);
            for (int n = 0; n < Wall.LINES + Wall.EACH; n++) {
                head.putInt(machines.one.get(n));
            }
            head.putInt(wide).putInt(high).putInt(steps).putInt((int) machines.instructions).putInt((int) machines.standing).putInt((int) machines.done).putFloat((float) ms).putInt((int) (now / 1000));
            machines.pixels(head.array(), 4 * HEAD, wide * high);
            return head.array();
        } finally {
            gpu.unlock();
        }
    }

    /** The machines go on with the story. @param more instructions that each could do since the last picture @param fast as much as there is time for @return ms on the GPU, if it is measured */
    private double calculate(long begin, double more, boolean fast, boolean measure) {
        ready = more > 0 ? Math.min(ready + more, 2000) : 0;
        double ms = 0;
        for (int n = 0; more > 0 && System.nanoTime() - begin < SPEND * 1e6; n++) {
            var thread = tale;
            if (job == null && thread != null && thread.isAlive()) {
                job = teller.crowd().next(n == 0 ? 1 : 2);
            }
            if (job == null || !fast && ready < job.work().most()) {
                break;
            }
            ready -= job.work().most();
            for (double time : Meter.read(machines.calculate(job, measure)).values()) {
                ms += time;
            }
            job = null;
        }
        return ms;
    }

    /** All machines leave their work and become a language model. @param whom only this one can end it @param luck null: always the same story */
    synchronized void tell(Object whom, String begin, java.util.Random luck, Consumer<java.util.List<Crowd.Part>> parts, Teller.Listener piece, Runnable over) {
        stop();
        boolean first = teller == null;
        if (first) {
            teller = new Teller(Teller.Way.BABIES, false);
        }
        Boolean done = alone(() -> {
            if (first) {
                machines.learn(teller.crowd());
            }
            machines.dress(true);
            listener = whom;
            ready = 0;
            return true;
        });
        if (done == null) {
            return;
        }
        parts.accept(teller.crowd().parts());
        tale = Thread.ofPlatform().daemon().name("story").start(() -> {
            try {
                teller.tell(begin, luck, Teller.CONTEXT, piece);
                over.run();
            } catch (java.util.concurrent.CancellationException e) {
                // nobody wants to hear the rest
            }
        });
    }

    private void stop() {
        var thread = tale;
        if (thread != null) {
            thread.interrupt();
            try {
                thread.join();
            } catch (InterruptedException e) {
                Thread.currentThread().interrupt();
            }
            tale = null;
        }
        alone(() -> job = null);
    }

    /** The story ends, and all machines go back to the first program. */
    synchronized void quiet(Object whom) {
        if (!whom.equals(listener)) {
            return;
        }
        stop();
        alone(() -> {
            listener = null;
            machines.dress(false);
            warm(machines);
            return true;
        });
    }

    /** They began long before, so each is somewhere else. */
    private void warm(Machines all) {
        all.orders.set(Wall.SHOWS, Wall.ITSELF);
        all.orders.set(Wall.PAUSE, 0);
        for (int n = 0; n < 50 && !closed; n++) {
            all.run(1000);
        }
        all.orders.set(Wall.CHOSEN, Machines.HERO);
        all.orders.set(Wall.AGAIN, Machines.HERO);
        all.orders.set(Wall.WITH, Machines.FAMOUS);
        all.run(0);
    }

    /** What the chosen machine does in the story. */
    String says() {
        return alone(() -> {
            if (listener == null) {
                return "";
            }
            var store = new int[Wall.LINES];
            for (int n = 0; n < store.length; n++) {
                store[n] = machines.one.get(n);
            }
            return teller.crowd().says(machines.orders.get(Wall.CHOSEN), store);
        });
    }

    /** A picture of the webcam, or null when it is off. */
    void camera(byte[] picture) {
        camera = picture;
        if (picture == null) {
            seen = null;
        }
    }

    void load(int[] program) {
        next = program;
    }

    /** @return ms of each kernel, measured a few seconds ago */
    Map<String, Double> kernels() {
        wanted = System.nanoTime();
        return kernels;
    }

    /** Meanwhile the wall stands still. */
    <T> T alone(java.util.function.Supplier<T> work) {
        gpu.lock();
        try {
            return closed ? null : work.get();
        } finally {
            gpu.unlock();
        }
    }

    /** The GPU has to be left alone before Java ends. */
    @PreDestroy
    void close() {
        closed = true;
        var thread = tale;
        if (thread != null) {
            thread.interrupt();
        }
        gpu.lock();
        gpu.unlock();
    }
}
