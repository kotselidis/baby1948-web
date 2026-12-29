package demo.baby;

import uk.ac.manchester.tornado.api.GridScheduler;
import uk.ac.manchester.tornado.api.KernelContext;
import uk.ac.manchester.tornado.api.TaskGraph;
import uk.ac.manchester.tornado.api.TornadoExecutionPlan;
import uk.ac.manchester.tornado.api.WorkerGrid1D;
import uk.ac.manchester.tornado.api.enums.DataTransferMode;
import uk.ac.manchester.tornado.api.types.arrays.IntArray;

/**
 * Looks for a program that gives a wanted answer, by trying: the only number that a program is given is 1, in line 10. Lines 1 to 8 are any
 * instructions with any of the lines 0 to 15, line 9 stops, and the answer is in the accumulator. Each program has a number, and
 * everybody goes through them in the same order.
 */
final class Hunt {

    static final int LINES = 32, FREE = 8, STEPS = 40;
    static final int EACH = 64, GROUPS = 1 << 16, BATCH = EACH * GROUPS; // programs that the GPU tries at once
    private static final int STOP = 7 << 13;

    /** Tries programs in a certain way. Gives how many of these are tried until the first that fits, or -1. */
    interface Way {
        int batch();

        int find(int round, int wanted);
    }

    static int mix(int h) {
        h = (h ^ (h >>> 16)) * 0x7feb352d;
        h = (h ^ (h >>> 15)) * 0x846ca68b;
        return h ^ (h >>> 16);
    }

    /** One of the eight instructions of a program. */
    static int code(int one, int two, int line) {
        int bits = line <= 4 ? one >>> ((line - 1) * 7) : two >>> ((line - 5) * 7);
        return (bits & 15) | ((bits >>> 4) & 7) << 13;
    }

    static int[] program(int round, int n) {
        var s = new int[LINES];
        int one = mix(n * 0x9e3779b9 + round * 0x632be5ab), two = mix(one + n);
        for (int line = 1; line <= FREE; line++) {
            s[line] = code(one, two, line);
        }
        s[9] = STOP;
        s[10] = 1;
        return s;
    }

    /** Each worker tries 64 programs and says which was the first that fits. */
    static void hunt(KernelContext gpu, IntArray orders, IntArray found) {
        int id = gpu.globalIdx;
        if (id < GROUPS) {
            int round = orders.get(0);
            int wanted = orders.get(1);
            int[] s = new int[LINES];
            int first = -1;
            for (int k = 0; k < EACH; k++) {
                int n = id * EACH + k;
                int one = mix(n * 0x9e3779b9 + round * 0x632be5ab);
                int two = mix(one + n);
                s[0] = 0;
                for (int line = 1; line <= 4; line++) {
                    int bits = one >>> ((line - 1) * 7);
                    s[line] = (bits & 15) | (((bits >>> 4) & 7) << 13);
                    bits = two >>> ((line - 1) * 7);
                    s[line + 4] = (bits & 15) | (((bits >>> 4) & 7) << 13);
                }
                s[9] = 57344;
                s[10] = 1;
                for (int line = 11; line < LINES; line++) {
                    s[line] = 0;
                }
                int a = 0;
                int control = 0;
                int runs = 1;
                for (int step = 0; step < STEPS; step++) {
                    if (runs == 1) {
                        control++;
                        int now = s[control & 31];
                        int line = now & 31;
                        int value = s[line];
                        int f = (now >>> 13) & 7;
                        if (f == 2) {
                            a = -value;
                        } else if (f == 3) {
                            s[line] = a;
                        } else if (f == 4 || f == 5) {
                            a -= value;
                        } else if (f == 0) {
                            control = value;
                        } else if (f == 1) {
                            control += value;
                        } else if (f == 6) {
                            control += a >>> 31;
                        } else {
                            runs = 0;
                        }
                    }
                }
                if (runs == 0 && a == wanted && first < 0) {
                    first = n;
                }
            }
            found.set(id, first);
        }
    }

    /** All on the GPU, with TornadoVM. */
    static final class OnGpu implements Way {
        private final IntArray orders = new IntArray(2), found = new IntArray(GROUPS);
        private final TornadoExecutionPlan plan;

        OnGpu() {
            var graph = new TaskGraph("hunt").transferToDevice(DataTransferMode.EVERY_EXECUTION, orders).task("try", Hunt::hunt, new KernelContext(), orders, found).transferToHost(DataTransferMode.EVERY_EXECUTION, found);
            var grid = new WorkerGrid1D(GROUPS);
            grid.setLocalWork(64, 1, 1);
            plan = new TornadoExecutionPlan(graph.snapshot()).withGridScheduler(new GridScheduler("hunt.try", grid));
        }

        @Override
        public int batch() {
            return BATCH;
        }

        @Override
        public int find(int round, int wanted) {
            orders.set(0, round);
            orders.set(1, wanted);
            plan.execute();
            for (int n = 0; n < GROUPS; n++) {
                if (found.get(n) >= 0) {
                    return found.get(n);
                }
            }
            return -1;
        }
    }

    /** One core of the CPU, one program after the other. It makes room for the pictures now and then, because in the browser they need the same core. */
    static final class Plain implements Way {
        @Override
        public int batch() {
            return BATCH;
        }

        @Override
        public int find(int round, int wanted) {
            var s = new int[LINES];
            long rested = System.nanoTime();
            for (int n = 0; n < BATCH; n++) {
                if (fits(s, round, n, wanted)) {
                    return n;
                }
                if ((n & 4095) == 0 && System.nanoTime() - rested > 12_000_000) {
                    Thread.yield();
                    rested = System.nanoTime();
                }
            }
            return -1;
        }

        private static boolean fits(int[] s, int round, int n, int wanted) {
            java.util.Arrays.fill(s, 0);
            int one = mix(n * 0x9e3779b9 + round * 0x632be5ab), two = mix(one + n);
            for (int line = 1; line <= FREE; line++) {
                s[line] = code(one, two, line);
            }
            s[9] = STOP;
            s[10] = 1;
            int a = 0, control = 0;
            for (int step = 0; step < STEPS; step++) {
                int now = s[++control & 31], line = now & 31, value = s[line];
                switch (now >>> 13 & 7) {
                    case 0 -> control = value;
                    case 1 -> control += value;
                    case 2 -> a = -value;
                    case 3 -> s[line] = a;
                    case 6 -> control += a >>> 31;
                    case 7 -> {
                        return a == wanted;
                    }
                    default -> a -= value;
                }
            }
            return false;
        }
    }
}
