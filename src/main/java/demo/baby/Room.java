package demo.baby;

import jakarta.annotation.PreDestroy;
import jakarta.enterprise.context.ApplicationScoped;
import java.nio.ByteBuffer;
import java.nio.ByteOrder;
import java.util.Map;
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

    void open() {
        Thread.ofPlatform().daemon().name("babies").start(() -> {
            gpu.lock();
            try {
                if (closed) {
                    return;
                }
                var all = new Machines();
                all.orders.set(Wall.SHOWS, Wall.ITSELF);
                all.orders.set(Wall.PAUSE, 0);
                for (int n = 0; n < 50 && !closed; n++) { // they began long before the page was opened, so each is somewhere else
                    all.run(1000);
                }
                all.orders.set(Wall.AGAIN, Machines.HERO);
                all.orders.set(Wall.WITH, Machines.FAMOUS);
                all.run(0);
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
            machines.orders.set(Wall.PAUSE, 24);
            machines.orders.set(Wall.SHOWS, look.camera && fresh != null ? Wall.PICTURE : Wall.ITSELF);
            var program = look.program != null && look.program.length == Wall.LINES ? look.program : next;
            if (program != null) {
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
            if (begin - wanted < 3_000_000_000L && begin - measured > 4_000_000_000L) { // it takes a little time, so only now and then, and only while somebody looks
                measured = begin;
                kernels = Meter.read(machines.measured(steps));
            } else {
                machines.run(steps);
            }
            double ms = (System.nanoTime() - begin) / 1e6;
            if (ms > PATIENCE || due >= 1) { // too slow, or there was more to do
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
        gpu.lock();
        gpu.unlock();
    }
}
