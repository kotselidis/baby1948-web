package demo.baby;

import java.lang.foreign.MemorySegment;
import java.lang.foreign.ValueLayout;
import java.util.function.IntFunction;
import uk.ac.manchester.tornado.api.GridScheduler;
import uk.ac.manchester.tornado.api.KernelContext;
import uk.ac.manchester.tornado.api.TaskGraph;
import uk.ac.manchester.tornado.api.TornadoExecutionPlan;
import uk.ac.manchester.tornado.api.TornadoExecutionResult;
import uk.ac.manchester.tornado.api.WorkerGrid1D;
import uk.ac.manchester.tornado.api.enums.DataTransferMode;
import uk.ac.manchester.tornado.api.enums.ProfilerMode;
import uk.ac.manchester.tornado.api.types.arrays.FloatArray;
import uk.ac.manchester.tornado.api.types.arrays.IntArray;

/** A million Babies on the GPU, and the eye that looks at them. */
final class Machines {

    /** This one starts with the page. It stands at the middle of the wall. */
    static final int HERO = 512 * Wall.SIDE + 511;
    static final int FAMOUS = 1 << 18;
    private static final int GROUP = 64;

    final IntArray orders = new IntArray(Wall.ORDERS);
    final FloatArray view = new FloatArray(Wall.VIEWS);
    final IntArray one = new IntArray(Wall.LINES + Wall.EACH);
    final IntArray own = new IntArray(Wall.LINES); // a program for the chosen one
    private final IntArray counts = new IntArray(3 * Wall.SIDE);
    private final IntArray stores = new IntArray(Wall.MANY * Wall.LINES);
    private final IntArray rest = new IntArray(Wall.MANY * Wall.EACH);
    private final IntArray picture = new IntArray(Wall.MANY / 4);
    private final IntArray pixels = new IntArray(Wall.WIDEST * Wall.HIGHEST / 4);
    private final TornadoExecutionPlan plan;
    private TornadoExecutionResult last;
    long instructions, standing, done;
    private int logged;

    Machines() {
        this(true, id -> Programs.first(number(id)));
    }

    /** @param whole also draws; if not, the Babies only run @param programs what each Baby has in its store at the beginning */
    Machines(boolean whole, IntFunction<int[]> programs) {
        var program = IntArray.fromArray(Programs.first(2));
        var free = IntArray.fromArray(free());
        for (int id = 0; id < Wall.MANY; id++) {
            int number = number(id);
            var store = programs.apply(id);
            MemorySegment.copy(store, 0, stores.getSegment(), ValueLayout.JAVA_INT, 4L * id * Wall.LINES, Wall.LINES);
            rest.set(id * Wall.EACH + Wall.NUMBER, number);
        }
        var graph = new TaskGraph("wall").transferToDevice(DataTransferMode.FIRST_EXECUTION, stores, rest, program, free)
                .transferToDevice(DataTransferMode.EVERY_EXECUTION, orders, own, view, picture)
                .task("before", Wall::copy, new KernelContext(), stores, rest, orders, one)
                .task("live", Wall::live, new KernelContext(), stores, rest, orders, program, own, one, picture, free)
                .task("count", Wall::count, new KernelContext(), rest, counts)
                .task("after", Wall::copy, new KernelContext(), stores, rest, orders, one);
        var grids = new GridScheduler();
        grids.addWorkerGrid("wall.before", grid(Wall.LINES + Wall.EACH));
        grids.addWorkerGrid("wall.live", grid(Wall.MANY));
        grids.addWorkerGrid("wall.count", grid(Wall.SIDE));
        grids.addWorkerGrid("wall.after", grid(Wall.LINES + Wall.EACH));
        if (whole) {
            int most = Wall.WIDEST * Wall.HIGHEST, small = most / Wall.SMALL / Wall.SMALL;
            var light = new FloatArray(most);
            var soft = new FloatArray(small);
            var softer = new FloatArray(small);
            graph = graph.transferToDevice(DataTransferMode.FIRST_EXECUTION, light)
                    .task("draw", Wall::draw, new KernelContext(), stores, rest, view, light)
                    .task("shrink", Wall::shrink, new KernelContext(), light, view, soft)
                    .task("across", Wall::soften, new KernelContext(), soft, view, softer, 1, 0)
                    .task("down", Wall::soften, new KernelContext(), softer, view, soft, 0, 1)
                    .task("develop", Wall::develop, new KernelContext(), light, soft, view, pixels)
                    .transferToHost(DataTransferMode.EVERY_EXECUTION, one, counts, pixels);
            grids.addWorkerGrid("wall.draw", grid(most));
            grids.addWorkerGrid("wall.shrink", grid(small));
            grids.addWorkerGrid("wall.across", grid(small));
            grids.addWorkerGrid("wall.down", grid(small));
            grids.addWorkerGrid("wall.develop", grid(most / 4));
        } else {
            graph = graph.transferToHost(DataTransferMode.EVERY_EXECUTION, one, counts).transferToHost(DataTransferMode.UNDER_DEMAND, stores, rest);
        }
        plan = new TornadoExecutionPlan(graph.snapshot()).withGridScheduler(grids);
        orders.set(Wall.AGAIN, -1);
        orders.set(Wall.CHOSEN, HERO);
        orders.set(Wall.STRONG, 256);
    }

    private static int number(int id) {
        return id == HERO ? FAMOUS : Wall.next(id, 0);
    }

    private static WorkerGrid1D grid(int size) {
        var grid = new WorkerGrid1D((size + GROUP - 1) / GROUP * GROUP);
        grid.setLocalWork(GROUP, 1, 1);
        return grid;
    }

    /** The bits that the first program does not use, and then which of them are on, for each step from dark to bright. */
    static int[] free() {
        var free = new int[(Wall.LEVELS + 1) * Wall.LINES];
        for (int n = 0; n < Wall.LINES; n++) {
            free[n] = n == 0 || n > Programs.FIRST_LAST ? -1 : n <= 17 ? 0xffff1fe0 : 0;
        }
        for (int bit = 0; bit < 32 * Wall.LINES; bit++) {
            int x = bit % 32, y = bit / 32, order = 0;
            for (int b = 0; b < 4; b++) { // spreads them evenly
                order = order << 2 | (x >> b & 1 ^ y >> b & 1) << 1 | y >> b & 1;
            }
            for (int level = 0; level < Wall.LEVELS; level++) {
                if ((free[y] >>> x & 1) == 1 && (order + 0.5) / 256 < level / (Wall.LEVELS - 1.0)) {
                    free[(level + 1) * Wall.LINES + y] |= 1 << x;
                }
            }
        }
        return free;
    }

    /** @param x,y the Baby at the middle @param offX,offY in dots from its corner @param scale dots for each pixel @param stays how much of the picture before is still seen. From far away the eye gets used to the dark. @param others how much one sees of all but the chosen one */
    void look(int x, int y, double offX, double offY, double scale, int wide, int high, double stays, double others) {
        int chosen = orders.get(Wall.CHOSEN);
        double far = Math.clamp(Math.log(scale / 0.6) / Math.log(12), 0, 1);
        double[] all = {x, y, offX, offY, scale, wide, high, stays, 1 + 6 * far * far, 0.9, 0.045 * far, others, chosen % Wall.SIDE, chosen / Wall.SIDE};
        for (int n = 0; n < all.length; n++) {
            view.set(n, (float) all[n]);
        }
    }

    /** The picture for the wall: one byte for each Baby, 0 is dark. */
    void show(byte[] bytes) {
        MemorySegment.copy(bytes, 0, picture.getSegment(), ValueLayout.JAVA_BYTE, 0, Wall.MANY);
    }

    void run(int steps) {
        orders.set(Wall.STEPS, steps);
        last = plan.execute();
        orders.set(Wall.AGAIN, -1);
        instructions = standing = done = 0;
        for (int row = 0; row < Wall.SIDE; row++) {
            instructions += counts.get(3 * row);
            standing += counts.get(3 * row + 1);
            done += counts.get(3 * row + 2);
        }
    }

    /** The same, and TornadoVM measures each kernel. @return what its profiler wrote */
    String measured(int steps) {
        plan.withProfiler(ProfilerMode.SILENT);
        run(steps);
        String log = last.getProfilerResult().getProfileLog(); // it grows with each measurement, and only its end is new
        String news = log.substring(log.length() < logged ? 0 : logged);
        logged = log.length();
        plan.withoutProfiler().clearProfiles();
        return news;
    }

    /** Fetches all stores, and what else belongs to each Baby. */
    IntArray[] all() {
        last.transferToHost(stores, rest);
        return new IntArray[] {stores, rest};
    }

    void pixels(byte[] to, int at, int size) {
        MemorySegment.copy(pixels.getSegment(), ValueLayout.JAVA_BYTE, 0, to, at, size);
    }
}
