package demo.baby;

import java.util.ArrayList;
import java.util.List;
import java.util.concurrent.CancellationException;
import java.util.concurrent.CompletableFuture;
import java.util.concurrent.ExecutionException;
import java.util.concurrent.LinkedBlockingQueue;
import java.util.concurrent.TimeUnit;
import java.util.function.IntBinaryOperator;
import uk.ac.manchester.tornado.api.KernelContext;
import uk.ac.manchester.tornado.api.types.arrays.IntArray;

/** Babies that calculate together: some multiply, others add up what those have found. The GPU carries the numbers from one to the next. */
final class Crowd {

    static final int LINES = Wall.LINES, LEVELS = 4, INPUTS = 4096, OUTPUTS = 4096, FRESH = 128, WIDEST = 32768, NARROW = 4096;
    static final int MOST = 640 * Wall.SIDE; // machines
    /** Orders: for each level the first machine and how many; then the first machine whose answer goes out, and how many; then how many get a new program. */
    static final int OUT = 2 * LEVELS, OUTS = OUT + 1, LOAD = OUT + 2, ORDERS = OUT + 3;

    /** Rows of sums. @param first,count of the machines of each level @param turned if the sums have the wrong sign @param most instructions of the slowest machine of each level, one after the other */
    record Work(String name, int[] first, int[] count, int rows, int across, boolean turned, int most) {
    }

    /** Something to calculate. @param fresh for each machine that gets a new program first: which one, and its lines */
    record Job(Work work, int[] numbers, int[] fresh, CompletableFuture<int[]> sums) {
    }

    private final List<int[]> programs = new ArrayList<>();
    private final List<int[]> wires = new ArrayList<>(); // from where, and how many
    private final List<Work> works = new ArrayList<>();
    private final LinkedBlockingQueue<Job> jobs = new LinkedBlockingQueue<>();
    private final int[] fresh = new int[FRESH * (LINES + 1)];
    private int loaded;

    // machines with the same work share their program here, which saves much memory
    private final int[][] times = new int[255][];
    private final java.util.Map<Integer, int[]> adds = new java.util.HashMap<>();

    private int[] times(int weight) {
        if (times[weight + 127] == null) {
            times[weight + 127] = Sums.times(weight);
        }
        return times[weight + 127];
    }

    /** @param weights rows of numbers from -127 to 127, or null if they come later @param input which input each weight multiplies */
    Work plan(String name, int rows, int across, byte[] weights, IntBinaryOperator input) {
        var first = new int[LEVELS];
        var count = new int[LEVELS];
        first[0] = programs.size();
        count[0] = rows * across;
        for (int r = 0; r < rows; r++) {
            for (int c = 0; c < across; c++) {
                programs.add(times(weights == null ? 0 : weights[r * across + c]));
                wires.add(new int[] {-1 - input.applyAsInt(r, c), 0});
            }
        }
        int width = across, level = 0, most = 29;
        while (width > 1) {
            int next = (width + Sums.MOST - 1) / Sums.MOST;
            level++;
            first[level] = programs.size();
            count[level] = rows * next;
            for (int r = 0; r < rows; r++) {
                for (int c = 0; c < next; c++) {
                    int many = Math.min(Sums.MOST, width - c * Sums.MOST);
                    programs.add(adds.computeIfAbsent(many, Sums::add));
                    wires.add(new int[] {first[level - 1] + r * width + c * Sums.MOST, many});
                }
            }
            most += Math.min(Sums.MOST, width) + 2;
            width = next;
        }
        var work = new Work(name, first, count, rows, across, level % 2 == 1, most);
        works.add(work);
        return work;
    }

    int machines() {
        return programs.size();
    }

    /** Machines that do one part of the model. @param from,to the first one, and the one after the last */
    record Part(String name, int from, int to) {
    }

    /** From top to bottom, for the names on the wall. */
    List<Part> parts() {
        var parts = new ArrayList<Part>();
        for (var work : works) {
            String layer = work.name.startsWith("Layer") ? work.name.substring(0, "Layer 1".length()) : "The choice";
            String name = work.name.contains("remembers") ? layer + ", memory" : layer;
            int last = LEVELS - 1;
            while (work.count[last] == 0) {
                last--;
            }
            int to = work.first[last] + work.count[last];
            if (!parts.isEmpty() && parts.getLast().name.equals(name)) {
                parts.add(new Part(name, parts.removeLast().from, to));
            } else {
                parts.add(new Part(name, work.first[0], to));
            }
        }
        return parts;
    }

    /** The programs of all machines at the beginning, and where each gets its numbers from. */
    void write(IntArray scripts, IntArray wire) {
        for (int id = 0; id < programs.size(); id++) {
            int[] program = programs.get(id);
            for (int n = 0; n < LINES; n++) {
                scripts.set(id * LINES + n, program[n]);
            }
            wire.set(id * 2, wires.get(id)[0]);
            wire.set(id * 2 + 1, wires.get(id)[1]);
        }
    }

    /** A machine gets a new program before the next work. */
    void program(int machine, int weight) {
        int at = loaded++ * (LINES + 1);
        fresh[at] = machine;
        System.arraycopy(times(weight), 0, fresh, at + 1, LINES);
    }

    /** Waits until the machines have done it. */
    int[] run(Work work, int[] numbers) {
        var job = new Job(work, numbers, java.util.Arrays.copyOf(fresh, loaded * (LINES + 1)), new CompletableFuture<>());
        loaded = 0;
        try {
            jobs.put(job);
            return job.sums.get();
        } catch (InterruptedException | ExecutionException e) {
            throw new CancellationException("The story was stopped");
        }
    }

    void forget() {
        jobs.clear();
        loaded = 0;
    }

    /** What is to be done next, or null if nobody asks within this time. */
    Job next(long millis) {
        try {
            return jobs.poll(millis, TimeUnit.MILLISECONDS);
        } catch (InterruptedException e) {
            Thread.currentThread().interrupt();
            return null;
        }
    }

    /** What a machine does, in words. @param store what it has in its store now */
    String says(int machine, int[] store) {
        for (var work : works) {
            for (int level = 0; level < LEVELS; level++) {
                int n = machine - work.first[level];
                if (n < 0 || n >= work.count[level]) {
                    continue;
                }
                if (level > 0) {
                    int many = wires.get(machine)[1];
                    return "%s. This Baby adds up %d numbers that other Babies have found.".formatted(work.name, many);
                }
                int weight = Sums.weight(store);
                if (work.name.contains("remembers")) {
                    int piece = (work.across == Teller.CONTEXT ? n % work.across : n / work.across % Teller.CONTEXT) + 1;
                    return (weight == 0 ? "%s. This Baby has room for a bit of word piece %d, and multiplies by 0 until then." : "%s. This Baby remembers a bit of word piece %d: it multiplies by %d.").formatted(work.name, piece, weight);
                }
                return "%s. This Baby is one of the 260,000 weights, the numbers that the model has learned: it multiplies by %d.".formatted(work.name, weight);
            }
        }
        return "This Baby has nothing to do. The model needs only %,d of them.".formatted(machines());
    }

    static void load(KernelContext gpu, IntArray fresh, IntArray orders, IntArray stores) {
        int id = gpu.globalIdx;
        if (id < orders.get(LOAD)) {
            int at = id * (LINES + 1);
            int machine = fresh.get(at);
            for (int n = 0; n < LINES; n++) {
                stores.set(machine * LINES + n, fresh.get(at + 1 + n));
            }
        }
    }

    /** A Baby gets its numbers, and runs until it stops. */
    static void work(KernelContext gpu, int level, IntArray orders, IntArray inputs, IntArray stores, IntArray rest, IntArray wire, IntArray results) {
        int id = gpu.globalIdx;
        if (id < orders.get(2 * level + 1)) {
            int machine = orders.get(2 * level) + id;
            int at = machine * LINES;
            int mine = machine * Wall.EACH;
            int[] s = new int[LINES];
            for (int n = 0; n < LINES; n++) {
                s[n] = stores.get(at + n);
            }
            int from = wire.get(machine * 2);
            int many = wire.get(machine * 2 + 1);
            int answer = 0;
            if (many == 0) {
                s[0] = inputs.get(-1 - from);
                answer = 30;
            } else {
                s[0] = results.get(from);
                for (int n = 1; n < many; n++) {
                    s[17 + n] = results.get(from + n);
                }
            }
            int a = 0;
            int control = 0;
            int count = 0;
            int runs = 1;
            for (int n = 0; n < 32; n++) {
                if (runs == 1) {
                    control++;
                    int now = s[control & 31];
                    int line = now & 31;
                    int value = s[line];
                    int f = (now >>> 13) & 7;
                    count++;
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
            for (int n = 0; n < LINES; n++) {
                stores.set(at + n, s[n]);
            }
            results.set(machine, s[answer]);
            rest.set(mine + Wall.ACCUMULATOR, a);
            rest.set(mine + Wall.CONTROL, control);
            rest.set(mine + Wall.REST, 1);
            rest.set(mine + Wall.BETWEEN, rest.get(mine + Wall.BETWEEN) + count);
        }
    }

    static void gather(KernelContext gpu, IntArray orders, IntArray results, IntArray outputs) {
        int id = gpu.globalIdx;
        if (id < orders.get(OUTS)) {
            outputs.set(id, results.get(orders.get(OUT) + id));
        }
    }

    /** All machines get the programs of the story (1), or the first program again, each with its own number (0). */
    static void dress(KernelContext gpu, IntArray which, IntArray scripts, IntArray program, IntArray stores, IntArray rest) {
        int id = gpu.globalIdx;
        if (id < Wall.MANY) {
            int at = id * LINES;
            int mine = id * Wall.EACH;
            if (which.get(0) == 1) {
                for (int n = 0; n < LINES; n++) {
                    int line = 0;
                    if (id < which.get(1)) {
                        line = scripts.get(at + n);
                    } else if (n == 1) {
                        line = 57344; // stop
                    }
                    stores.set(at + n, line);
                }
                rest.set(mine + Wall.REST, 1000);
            } else {
                int number = rest.get(mine + Wall.NUMBER);
                if (number < 2) {
                    number = Wall.next(id, 0);
                    rest.set(mine + Wall.NUMBER, number);
                }
                for (int n = 0; n < LINES; n++) {
                    stores.set(at + n, program.get(n));
                }
                stores.set(at + 19, -number);
                stores.set(at + 20, number - 1);
                stores.set(at + 22, 1 - number);
                rest.set(mine + Wall.REST, 0);
            }
            rest.set(mine + Wall.ACCUMULATOR, 0);
            rest.set(mine + Wall.CONTROL, 0);
            rest.set(mine + Wall.DID, 0);
            rest.set(mine + Wall.BETWEEN, 0);
        }
    }
}
