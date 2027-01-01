package demo.baby;

import java.io.ByteArrayOutputStream;
import java.io.IOException;
import java.io.UncheckedIOException;
import java.nio.ByteBuffer;
import java.nio.ByteOrder;
import java.nio.charset.StandardCharsets;
import java.util.ArrayList;
import java.util.Arrays;
import java.util.HashMap;
import java.util.List;
import java.util.Map;
import java.util.Random;

/** A language model with 260,000 weights that tells stories. Its multiplications and sums are done in one of three ways. */
final class Teller {

    enum Way { FLOATS, WHOLE, BABIES }

    /** Numbers from -127 to 127, and for each row what they have to be multiplied by. */
    record Table(int rows, int across, float[] exact, byte[] whole, float[] scale) {
    }

    /** A word piece that could come next. @param chance in percent @param taken if it is the one that came */
    record Guess(String text, double chance, boolean taken) {
    }

    interface Listener {
        /** @param guesses the likeliest pieces, the best one first, and the one that came; empty if the visitor wrote it */
        void hears(String piece, List<Guess> guesses);
    }

    static final int CONTEXT = 512, GUESSES = 3;
    final Way way;
    private final boolean checks;
    int dim, hidden, layers, heads, pairs, words, head;
    private float[] embedding, before, between, end;
    private final Table[][] tables; // for each layer q, k, v, o, 1, 2, 3
    private Table words2;
    private final Crowd crowd = new Crowd();
    private final Crowd.Work[][] works;
    private Crowd.Work scores;
    private final Crowd.Work[][] asks; // for each layer: keys, values
    private final float[][][] keys, values;
    private final byte[][][] wholeKeys, wholeValues;
    private final float[][][] keyScale, valueScale;
    private final byte[][] pieces;
    private final float[] value; // which pieces go together first
    private final Map<String, Integer> numbers = new HashMap<>();
    long sums, wrong, products, others, chain;

    /** @param checks calculates all sums again, in plain Java, and counts the wrong ones */
    Teller(Way way, boolean checks) {
        this.way = way;
        this.checks = checks;
        var in = ByteBuffer.wrap(file("stories260K.bin")).order(ByteOrder.LITTLE_ENDIAN);
        dim = in.getInt(); hidden = in.getInt(); layers = in.getInt(); heads = in.getInt(); pairs = in.getInt(); words = in.getInt(); in.getInt();
        head = dim / heads;
        embedding = floats(in, words * dim);
        before = floats(in, layers * dim);
        int kv = head * pairs;
        int[][] shapes = {{dim, dim}, {kv, dim}, {kv, dim}, {dim, dim}, {hidden, dim}, {dim, hidden}, {hidden, dim}};
        tables = new Table[layers][7];
        for (int t = 0; t < 7; t++) {
            if (t == 4) {
                between = floats(in, layers * dim);
            }
            for (int l = 0; l < layers; l++) {
                tables[l][t] = table(shapes[t][0], shapes[t][1], floats(in, shapes[t][0] * shapes[t][1]));
            }
        }
        end = floats(in, dim);
        words2 = table(words, dim, embedding);
        works = new Crowd.Work[layers][];
        asks = new Crowd.Work[layers][];
        keys = new float[layers][CONTEXT][];
        values = new float[layers][CONTEXT][];
        wholeKeys = new byte[layers][CONTEXT][];
        wholeValues = new byte[layers][CONTEXT][];
        keyScale = new float[layers][CONTEXT][pairs];
        valueScale = new float[layers][CONTEXT][pairs];
        if (way == Way.BABIES) {
            for (int l = 0; l < layers; l++) {
                String layer = "Layer " + (l + 1) + " of " + layers;
                works[l] = new Crowd.Work[] {crowd.plan(layer + " looks for what matters in the story so far", dim + 2 * kv, dim, together(tables[l][0], tables[l][1], tables[l][2]), (r, c) -> c),
                        crowd.plan(layer + " puts together what it found there", dim, dim, tables[l][3].whole, (r, c) -> c), crowd.plan(layer + " thinks it over", 2 * hidden, dim, together(tables[l][4], tables[l][6]), (r, c) -> c), crowd.plan(layer + " sums up what it thought", dim, hidden, tables[l][5].whole, (r, c) -> c)};
                asks[l] = new Crowd.Work[] {crowd.plan(layer + " remembers the story, to know where to look", heads * CONTEXT, head, null, (r, c) -> r / CONTEXT * head + c), crowd.plan(layer + " remembers the story, and what it says there", heads * head, CONTEXT, null, (r, c) -> r / head * CONTEXT + c)};
            }
            scores = crowd.plan("The last step says how likely each piece of a word is to come next", words, dim, words2.whole, (r, c) -> c);
        }
        var names = ByteBuffer.wrap(file("tok512.bin")).order(ByteOrder.LITTLE_ENDIAN);
        names.getInt();
        pieces = new byte[words][];
        value = new float[words];
        for (int n = 0; n < words; n++) {
            value[n] = names.getFloat();
            pieces[n] = new byte[names.getInt()];
            names.get(pieces[n]);
            numbers.putIfAbsent(new String(pieces[n], StandardCharsets.UTF_8), n);
        }
    }

    Crowd crowd() {
        return crowd;
    }

    private static byte[] file(String name) {
        try (var in = Teller.class.getResourceAsStream("/data/story/" + name)) {
            return in.readAllBytes();
        } catch (IOException e) {
            throw new UncheckedIOException(e);
        }
    }

    private static float[] floats(ByteBuffer in, int many) {
        var all = new float[many];
        in.asFloatBuffer().get(all);
        in.position(in.position() + 4 * many);
        return all;
    }

    private static Table table(int rows, int across, float[] exact) {
        var whole = new byte[exact.length];
        var scale = new float[rows];
        for (int r = 0; r < rows; r++) {
            scale[r] = most(exact, r * across, across) / 127;
            for (int c = 0; c < across; c++) {
                whole[r * across + c] = (byte) Math.round(exact[r * across + c] / scale[r]);
            }
        }
        return new Table(rows, across, exact, whole, scale);
    }

    private static byte[] together(Table... all) {
        var out = new ByteArrayOutputStream();
        for (var t : all) {
            out.write(t.whole, 0, t.whole.length);
        }
        return out.toByteArray();
    }

    private static float most(float[] x, int from, int many) {
        float most = 1e-20f;
        for (int n = from; n < from + many; n++) {
            most = Math.max(most, Math.abs(x[n]));
        }
        return most;
    }

    private static int[] whole(float[] x, float scale) {
        var w = new int[x.length];
        for (int n = 0; n < w.length; n++) {
            w[n] = Math.round(x[n] / scale);
        }
        return w;
    }

    /** Multiplies tables that all have the same input. */
    private float[][] times(float[] x, Crowd.Work work, Table... all) {
        var out = new float[all.length][];
        float scale = most(x, 0, x.length) / 32767;
        int[] w = whole(x, scale);
        int[] found = way == Way.BABIES ? crowd.run(work, w) : null;
        int at = 0;
        for (int t = 0; t < all.length; t++) {
            var table = all[t];
            out[t] = new float[table.rows];
            for (int r = 0; r < table.rows; r++) {
                if (way == Way.FLOATS) {
                    float sum = 0;
                    for (int c = 0; c < table.across; c++) {
                        sum += table.exact[r * table.across + c] * x[c];
                    }
                    out[t][r] = sum;
                } else {
                    int sum = 0;
                    for (int c = 0; c < table.across && javaToo(); c++) {
                        sum += table.whole[r * table.across + c] * w[c];
                    }
                    out[t][r] = check(sum, found, at++) * table.scale[r] * scale;
                }
            }
            products += (long) table.rows * table.across;
        }
        chain += work == null ? 0 : work.most();
        return out;
    }

    private boolean javaToo() {
        return way == Way.WHOLE || checks;
    }

    private int check(int sum, int[] found, int at) {
        sums++;
        if (checks && found != null && found[at] != sum) {
            wrong++;
        }
        return found != null ? found[at] : sum;
    }

    private void calm(float[] x, float[] weights, int from) {
        float ss = 0;
        for (float v : x) {
            ss += v * v;
        }
        ss = (float) (1 / Math.sqrt(ss / x.length + 1e-5f));
        for (int n = 0; n < x.length; n++) {
            x[n] = weights[from + n] * (ss * x[n]);
        }
        others += 3L * x.length;
    }

    private static void soften(float[] x, int from, int many) {
        float top = Float.NEGATIVE_INFINITY, sum = 0;
        for (int n = from; n < from + many; n++) {
            top = Math.max(top, x[n]);
        }
        for (int n = from; n < from + many; n++) {
            x[n] = (float) Math.exp(x[n] - top);
            sum += x[n];
        }
        for (int n = from; n < from + many; n++) {
            x[n] /= sum;
        }
    }

    /** @return how likely each word piece is after this one, before the softmax */
    float[] next(int word, int pos) {
        var x = Arrays.copyOfRange(embedding, word * dim, word * dim + dim);
        int kv = head * pairs, many = heads / pairs;
        for (int l = 0; l < layers; l++) {
            var t = tables[l];
            var in = x.clone();
            calm(in, before, l * dim);
            var work = works[l];
            var qkv = times(in, work == null ? null : work[0], t[0], t[1], t[2]);
            for (int n = 0; n < dim; n += 2) {
                double turn = pos / Math.pow(10000, n % head / (double) head);
                float c = (float) Math.cos(turn), s = (float) Math.sin(turn);
                for (int which = 0; which < (n < kv ? 2 : 1); which++) {
                    float a = qkv[which][n], b = qkv[which][n + 1];
                    qkv[which][n] = a * c - b * s;
                    qkv[which][n + 1] = a * s + b * c;
                    others += 4;
                }
            }
            remember(l, pos, qkv[1], qkv[2]);
            var seen = attend(l, pos, qkv[0]);
            var out = times(seen, work == null ? null : work[1], t[3])[0];
            add(x, out);
            in = x.clone();
            calm(in, between, l * dim);
            var both = times(in, work == null ? null : work[2], t[4], t[6]);
            for (int n = 0; n < hidden; n++) {
                both[0][n] = (float) (both[0][n] / (1 + Math.exp(-both[0][n]))) * both[1][n];
            }
            others += 2L * hidden;
            add(x, times(both[0], work == null ? null : work[3], t[5])[0]);
        }
        calm(x, end, 0);
        return times(x, scores, words2)[0];
    }

    private static void add(float[] x, float[] more) {
        for (int n = 0; n < x.length; n++) {
            x[n] += more[n];
        }
    }

    /** Keys and values become programs too. */
    private void remember(int l, int pos, float[] k, float[] v) {
        keys[l][pos] = k;
        values[l][pos] = v;
        wholeKeys[l][pos] = new byte[k.length];
        wholeValues[l][pos] = new byte[v.length];
        int many = heads / pairs;
        for (int p = 0; p < pairs; p++) {
            float a = keyScale[l][pos][p] = most(k, p * head, head) / 127, b = valueScale[l][pos][p] = most(v, p * head, head) / 127;
            for (int n = p * head; n < p * head + head; n++) {
                wholeKeys[l][pos][n] = (byte) Math.round(k[n] / a);
                wholeValues[l][pos][n] = (byte) Math.round(v[n] / b);
                for (int h = p * many; h < p * many + many && way == Way.BABIES; h++) {
                    crowd.program(asks[l][0].first()[0] + (h * CONTEXT + pos) * head + n % head, wholeKeys[l][pos][n]);
                    crowd.program(asks[l][1].first()[0] + (h * head + n % head) * CONTEXT + pos, wholeValues[l][pos][n]);
                }
            }
        }
    }

    private float[] attend(int l, int pos, float[] q) {
        int many = heads / pairs, now = pos + 1;
        float root = (float) Math.sqrt(head), scale = most(q, 0, dim) / 32767;
        int[] w = whole(q, scale);
        int[] found = way == Way.BABIES ? crowd.run(asks[l][0], w) : null;
        var look = new float[heads * CONTEXT];
        for (int h = 0; h < heads; h++) {
            int p = h / many;
            for (int t = 0; t < now; t++) {
                float exact = 0;
                int sum = 0;
                for (int n = 0; n < head && (found == null || checks); n++) {
                    exact += q[h * head + n] * keys[l][t][p * head + n];
                    sum += w[h * head + n] * wholeKeys[l][t][p * head + n];
                }
                look[h * CONTEXT + t] = (way == Way.FLOATS ? exact : check(sum, found, h * CONTEXT + t) * scale * keyScale[l][t][p]) / root;
            }
            soften(look, h * CONTEXT, now);
        }
        products += 2L * heads * head * now;
        var out = new float[dim];
        var heavy = look.clone();
        for (int h = 0; h < heads; h++) {
            for (int t = 0; t < now; t++) {
                heavy[h * CONTEXT + t] *= valueScale[l][t][h / many];
            }
        }
        others += 2L * heads * now;
        scale = most(heavy, 0, heavy.length) / 32767;
        w = whole(heavy, scale);
        found = way == Way.BABIES ? crowd.run(asks[l][1], w) : null;
        for (int h = 0; h < heads; h++) {
            for (int n = 0; n < head; n++) {
                float exact = 0;
                int sum = 0;
                for (int t = 0; t < now && (found == null || checks); t++) {
                    exact += look[h * CONTEXT + t] * values[l][t][h / many * head + n];
                    sum += w[h * CONTEXT + t] * wholeValues[l][t][h / many * head + n];
                }
                out[h * head + n] = way == Way.FLOATS ? exact : check(sum, found, h * head + n) * scale;
            }
        }
        if (way == Way.BABIES) {
            chain += asks[l][0].most() + asks[l][1].most();
        }
        return out;
    }

    /** Cuts a text into word pieces, as the model has learned it. */
    List<Integer> cut(String text) {
        var all = new ArrayList<Integer>();
        for (int letter : (" " + text).codePoints().toArray()) {
            String one = Character.toString(letter);
            if (numbers.containsKey(one)) {
                all.add(numbers.get(one));
            } else {
                for (byte b : one.getBytes(StandardCharsets.UTF_8)) {
                    all.add((b & 255) + 3);
                }
            }
        }
        while (true) {
            int best = -1, piece = -1;
            for (int n = 0; n + 1 < all.size(); n++) {
                Integer both = numbers.get(new String(pieces[all.get(n)], StandardCharsets.UTF_8) + new String(pieces[all.get(n + 1)], StandardCharsets.UTF_8));
                if (both != null && (best < 0 || value[both] > value[piece])) {
                    best = n;
                    piece = both;
                }
            }
            if (best < 0) {
                return all;
            }
            all.set(best, piece);
            all.remove(best + 1);
        }
    }

    /** @param begin how the story begins, or an empty text @param luck null: always the most likely piece @param listener hears each piece */
    void tell(String begin, Random luck, int most, Listener listener) {
        crowd.forget();
        var given = begin.isBlank() ? List.<Integer>of() : cut(begin.strip());
        var bytes = new ByteArrayOutputStream(); // a letter can be in more than one piece
        int word = 1;
        for (int pos = 0; pos < Math.min(most, CONTEXT); pos++) {
            float[] likely = next(word, pos);
            var chances = likely.clone();
            int then = pos < given.size() ? given.get(pos) : luck == null ? best(likely) : pick(likely, luck);
            if (then == 1 || then == 2) {
                break;
            }
            byte[] piece = pieces[then];
            String text = new String(piece, StandardCharsets.UTF_8);
            if (text.matches("<0x[0-9A-F]{2}>")) {
                bytes.write(Integer.parseInt(text.substring(3, 5), 16));
            } else {
                int skip = word == 1 && piece.length > 0 && piece[0] == ' ' ? 1 : 0;
                bytes.write(piece, skip, piece.length - skip);
            }
            String letters = bytes.toString(StandardCharsets.UTF_8);
            if (!letters.endsWith("\ufffd") || bytes.size() > 3) {
                bytes.reset();
                listener.hears(letters, pos < given.size() ? List.of() : guesses(chances, then));
            }
            word = then;
        }
    }

    private List<Guess> guesses(float[] likely, int taken) {
        soften(likely, 0, likely.length);
        var all = new ArrayList<Guess>();
        var left = likely.clone();
        for (int n = 0; n < GUESSES; n++) {
            int best = best(left);
            left[best] = -1;
            if (n == GUESSES - 1 && left[taken] >= 0) {
                best = taken; // chance took an unlikely one
            }
            all.add(new Guess(new String(pieces[best], StandardCharsets.UTF_8), likely[best] * 100, best == taken));
        }
        return all;
    }

    private static int best(float[] likely) {
        int best = 0;
        for (int n = 1; n < likely.length; n++) {
            best = likely[n] > likely[best] ? n : best;
        }
        return best;
    }

    /** One of the likely pieces, by chance. Those that are very unlikely are left out. */
    private static int pick(float[] likely, Random luck) {
        for (int n = 0; n < likely.length; n++) {
            likely[n] /= 0.8f;
        }
        soften(likely, 0, likely.length);
        var order = new ArrayList<Integer>();
        for (int n = 0; n < likely.length; n++) {
            order.add(n);
        }
        order.sort((a, b) -> Float.compare(likely[b], likely[a]));
        float all = 0;
        int many = 0;
        while (many < order.size() && all < 0.9f) {
            all += likely[order.get(many++)];
        }
        float at = luck.nextFloat() * all;
        for (int n = 0; n < many; n++) {
            at -= likely[order.get(n)];
            if (at < 0) {
                return order.get(n);
            }
        }
        return order.get(0);
    }
}
