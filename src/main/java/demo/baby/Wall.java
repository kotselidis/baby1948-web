package demo.baby;

import uk.ac.manchester.tornado.api.KernelContext;
import uk.ac.manchester.tornado.api.math.TornadoMath;
import uk.ac.manchester.tornado.api.types.arrays.FloatArray;
import uk.ac.manchester.tornado.api.types.arrays.IntArray;

/** The kernels: a wall of 1024 x 1024 Babies that run, and the picture of it. */
final class Wall {

    static final int SIDE = 1024, MANY = SIDE * SIDE;
    static final int LINES = 32;
    /** What each Baby has beside its store: accumulator, control, for how many pictures it has stood still, its number, how many numbers it has done, instructions in this picture, and those before it. */
    static final int EACH = 8, ACCUMULATOR = 0, CONTROL = 1, REST = 2, NUMBER = 3, DONE = 4, DID = 5, BETWEEN = 6;
    static final int LEVELS = 33; // from no free bit to all of them

    /** Orders: instructions to run, how long a Baby rests, which one starts again (or -1), its number (0: it gets its own program instead), which one is copied out, what the wall shows, how strong that is (0 to 256). */
    static final int ORDERS = 8, STEPS = 0, PAUSE = 1, AGAIN = 2, WITH = 3, CHOSEN = 4, SHOWS = 5, STRONG = 6;
    static final int NOTHING = 0, ITSELF = 1, PICTURE = 2;

    static final int PITCH = 36; // dots from one screen to the next: 32, and a gap of 4
    static final int WIDEST = 2560, HIGHEST = 1600, SMALL = 4;
    /** View: the Baby at the middle, and how far from its corner the middle is, in dots; dots for each pixel; width and height of the picture; how much of the picture before is still seen; how bright; how strong the glow is; what still counts as black; how much one sees of the others, and which one is always seen. */
    static final int VIEWS = 14, BABY_X = 0, BABY_Y = 1, OFF_X = 2, OFF_Y = 3, SCALE = 4, WIDTH = 5, HEIGHT = 6, STAYS = 7, BRIGHT = 8, GLOW = 9, BLACK = 10, OTHERS = 11, STAR_X = 12, STAR_Y = 13;

    private Wall() {
    }

    /** Copies one Baby out, for the page and for the wall that shows it. */
    static void copy(KernelContext gpu, IntArray stores, IntArray rest, IntArray orders, IntArray one) {
        int id = gpu.globalIdx;
        if (id < LINES + EACH) {
            int chosen = orders.get(CHOSEN);
            if (id < LINES) {
                one.set(id, stores.get(chosen * LINES + id));
            } else {
                one.set(id, rest.get(chosen * EACH + id - LINES));
            }
        }
    }

    /** A number between 2 and 20001 for a Baby that starts again. */
    static int next(int id, int round) {
        int h = id * 374761393 + round * 668265263 + 1274126177;
        h = (h ^ (h >>> 13)) * 1274126177;
        h = h ^ (h >>> 16);
        return (h & 0x7fffffff) % 20000 + 2;
    }

    /** All Babies run some instructions. One that has finished gets the next number. The bits that no program uses show the picture of the wall. */
    static void live(KernelContext gpu, IntArray stores, IntArray rest, IntArray orders, IntArray program, IntArray own, IntArray one, IntArray picture, IntArray free) {
        int id = gpu.globalIdx;
        if (id < MANY) {
            int at = id * LINES;
            int mine = id * EACH;
            int[] s = new int[LINES];
            for (int n = 0; n < LINES; n++) {
                s[n] = stores.get(at + n);
            }
            int a = rest.get(mine + ACCUMULATOR);
            int control = rest.get(mine + CONTROL);
            int stands = rest.get(mine + REST);
            int again = orders.get(AGAIN);
            if ((stands > orders.get(PAUSE) && id != orders.get(CHOSEN)) || again == id) { // the one that people look at keeps its answer
                int number = orders.get(WITH);
                if (again != id) {
                    int round = rest.get(mine + DONE) + 1;
                    rest.set(mine + DONE, round);
                    number = next(id, round);
                }
                for (int n = 0; n < LINES; n++) {
                    s[n] = program.get(n);
                }
                if (number > 0) {
                    s[19] = -number;
                    s[20] = number - 1;
                    s[22] = 1 - number;
                } else {
                    for (int n = 0; n < LINES; n++) {
                        s[n] = own.get(n);
                    }
                }
                rest.set(mine + NUMBER, number);
                a = 0;
                control = 0;
                stands = 0;
            }

            int steps = orders.get(STEPS);
            int did = 0;
            int runs = 1;
            if (stands > 0) {
                runs = 0;
            }
            for (int n = 0; n < steps; n++) {
                if (runs == 1) {
                    control++;
                    int now = s[control & 31];
                    int line = now & 31;
                    int value = s[line];
                    int f = (now >>> 13) & 7;
                    did++;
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
            if (runs == 0) {
                stands++;
            }

            int shows = orders.get(SHOWS);
            if (shows > 0 && rest.get(mine + NUMBER) > 0) {
                int x = id % SIDE;
                int y = id / SIDE;
                int light = 0;
                if (shows == ITSELF) {
                    int bit = (one.get(y / 32) >>> (x / 32)) & 1;
                    light = (int) (dot((x % 32 + 0.5f) / 32f, (y % 32 + 0.5f) / 32f, bit, 0.05f) * 255f);
                } else {
                    light = (picture.get(id >> 2) >>> ((id & 3) * 8)) & 255;
                }
                int round = 32640;
                if (shows == PICTURE) { // neighbors round differently, so soft shades have no steps
                    int across = x & 3;
                    int mixed = across ^ (y & 3);
                    int order = ((mixed & 1) << 3) | ((across & 1) << 2) | (mixed & 2) | (across >> 1);
                    round = 2040 + 4080 * order;
                }
                int level = (light * orders.get(STRONG) * (LEVELS - 1) + round) / 65280;
                if (id == orders.get(CHOSEN)) {
                    level = 0; // the one that people look at stays clean
                }
                for (int n = 0; n < LINES; n++) {
                    int may = free.get(n);
                    s[n] = (s[n] & ~may) | free.get((level + 1) * LINES + n);
                }
            }
            for (int n = 0; n < LINES; n++) {
                stores.set(at + n, s[n]);
            }
            rest.set(mine + ACCUMULATOR, a);
            rest.set(mine + CONTROL, control);
            rest.set(mine + REST, stands);
            rest.set(mine + DID, did + rest.get(mine + BETWEEN));
            rest.set(mine + BETWEEN, 0);
        }
    }

    /** Counts for each row of Babies: instructions, those that stand still, numbers done. */
    static void count(KernelContext gpu, IntArray rest, IntArray counts) {
        int id = gpu.globalIdx;
        if (id < SIDE) {
            int did = 0;
            int stand = 0;
            int done = 0;
            for (int n = 0; n < SIDE; n++) {
                int mine = (id * SIDE + n) * EACH;
                did += rest.get(mine + DID);
                if (rest.get(mine + REST) > 0) {
                    stand++;
                }
                done += rest.get(mine + DONE);
            }
            counts.set(3 * id, did);
            counts.set(3 * id + 1, stand);
            counts.set(3 * id + 2, done);
        }
    }

    /** A dot of the screen: a small point for a zero, a dash for a one. x and y from 0 to 1. */
    static float dot(float x, float y, int bit, float soft) {
        float dy = y - 0.5f;
        float dx = x - 0.5f;
        float size = 0.10f;
        float bright = 0.42f;
        if (bit == 1) {
            dx = TornadoMath.max(0f, TornadoMath.abs(dx) - 0.24f);
            size = 0.19f;
            bright = 1f;
        }
        float far = TornadoMath.sqrt(dx * dx + dy * dy);
        float t = TornadoMath.max(0f, TornadoMath.min(1f, (size + soft - far) / (2f * soft)));
        return bright * t * t * (3f - 2f * t);
    }

    static int ones(int v) {
        int c = v - ((v >>> 1) & 0x55555555);
        c = (c & 0x33333333) + ((c >>> 2) & 0x33333333);
        return (((c + (c >>> 4)) & 0x0f0f0f0f) * 0x01010101) >>> 24;
    }

    /** How many ones are left of x in a line, x may lie within a dot. */
    static float before(int line, float x) {
        int i = (int) x;
        if (i > 31) {
            return ones(line);
        }
        return ones(line & ((1 << i) - 1)) + (x - i) * ((line >>> i) & 1);
    }

    static void draw(KernelContext gpu, IntArray stores, IntArray rest, FloatArray view, FloatArray light) {
        int id = gpu.globalIdx;
        int wide = (int) view.get(WIDTH);
        int high = (int) view.get(HEIGHT);
        if (id < wide * high) {
            int py = id / wide;
            int px = id - py * wide;
            float scale = view.get(SCALE);
            float u = view.get(OFF_X) + (px + 0.5f - wide * 0.5f) * scale;
            float v = view.get(OFF_Y) + (py + 0.5f - high * 0.5f) * scale;
            int baseX = (int) view.get(BABY_X);
            int baseY = (int) view.get(BABY_Y);
            float near = TornadoMath.max(0f, TornadoMath.min(1f, (0.75f - scale) / 0.4f)); // 1: dots with a shape, 0: only how many there are
            float others = view.get(OTHERS);
            int starX = (int) view.get(STAR_X);
            int starY = (int) view.get(STAR_Y);
            float sum = 0f;
            if (near > 0f) {
                int cx = (int) TornadoMath.floor(u / PITCH);
                int cy = (int) TornadoMath.floor(v / PITCH);
                int bx = baseX + cx;
                int by = baseY + cy;
                if (bx >= 0 && bx < SIDE && by >= 0 && by < SIDE) {
                    float x = u - cx * PITCH - 2f;
                    float y = v - cy * PITCH - 2f;
                    float ex = TornadoMath.max(0f, TornadoMath.abs(x - 16f) - 14.8f);
                    float ey = TornadoMath.max(0f, TornadoMath.abs(y - 16f) - 14.8f);
                    float edge = TornadoMath.sqrt(ex * ex + ey * ey) - 2.4f;
                    float glass = TornadoMath.max(0f, TornadoMath.min(1f, 0.5f - edge / TornadoMath.max(0.1f, scale)));
                    float value = glass * 0.018f;
                    if (x >= 0f && x < 32f && y >= 0f && y < 32f) {
                        int i = (int) x;
                        int j = (int) y;
                        int baby = by * SIDE + bx;
                        int bit = (stores.get(baby * LINES + j) >>> i) & 1;
                        float bright = dot(x - i, y - j, bit, TornadoMath.max(0.06f, scale * 0.7f));
                        if (j == (rest.get(baby * EACH + CONTROL) & 31)) {
                            bright *= 1.5f; // the line that it works on is brighter
                        }
                        value += bright;
                    }
                    if (bx != starX || by != starY) {
                        value *= others;
                    }
                    sum += near * value;
                }
            }
            if (near < 1f) {
                float left = u - scale * 0.5f;
                float right = u + scale * 0.5f;
                float top = v - scale * 0.5f;
                float bottom = v + scale * 0.5f;
                int x1 = (int) TornadoMath.floor(left / PITCH);
                int x2 = (int) TornadoMath.floor(right / PITCH);
                int y1 = (int) TornadoMath.floor(top / PITCH);
                int y2 = (int) TornadoMath.floor(bottom / PITCH);
                float ones = 0f;
                float all = 0f;
                for (int cy = y1; cy <= y2; cy++) {
                    int by = baseY + cy;
                    if (by >= 0 && by < SIDE) {
                        float from = TornadoMath.max(0f, TornadoMath.min(32f, top - cy * PITCH - 2f));
                        float to = TornadoMath.max(0f, TornadoMath.min(32f, bottom - cy * PITCH - 2f));
                        for (int cx = x1; cx <= x2; cx++) {
                            int bx = baseX + cx;
                            if (bx >= 0 && bx < SIDE) {
                                float a = TornadoMath.max(0f, TornadoMath.min(32f, left - cx * PITCH - 2f));
                                float b = TornadoMath.max(0f, TornadoMath.min(32f, right - cx * PITCH - 2f));
                                if (b > a) {
                                    int baby = by * SIDE + bx;
                                    float mine = 0f;
                                    int last = TornadoMath.min(31, (int) to);
                                    for (int j = (int) from; j <= last; j++) {
                                        float part = TornadoMath.min(to, j + 1f) - TornadoMath.max(from, (float) j);
                                        int line = stores.get(baby * LINES + j);
                                        mine += part * (before(line, b) - before(line, a));
                                    }
                                    int stands = rest.get(baby * EACH + REST);
                                    float flash = 0f;
                                    if (stands > 0) {
                                        flash = 1.6f * TornadoMath.max(0f, 1f - stands / 24f);
                                    }
                                    float seen = others;
                                    if (bx == starX && by == starY) {
                                        seen = 1f;
                                    }
                                    ones += seen * mine * (1f + flash);
                                    all += seen * (b - a) * (to - from);
                                }
                            }
                        }
                    }
                }
                sum += (1f - near) * (all * 0.022f + ones * 0.235f) / (scale * scale);
            }
            float stays = view.get(STAYS);
            float old = light.get(id);
            float value = TornadoMath.max(0f, sum - view.get(BLACK)) * view.get(BRIGHT);
            light.set(id, TornadoMath.max(value, old * stays + value * (1f - stays)));
        }
    }

    /** What is bright, in a smaller picture. */
    static void shrink(KernelContext gpu, FloatArray light, FloatArray view, FloatArray small) {
        int id = gpu.globalIdx;
        int wide = (int) view.get(WIDTH) / SMALL;
        int high = (int) view.get(HEIGHT) / SMALL;
        if (id < wide * high) {
            int y = id / wide;
            int x = id - y * wide;
            float sum = 0f;
            for (int n = 0; n < SMALL * SMALL; n++) {
                sum += light.get((y * SMALL + n / SMALL) * wide * SMALL + x * SMALL + n % SMALL);
            }
            small.set(id, sum / (SMALL * SMALL));
        }
    }

    /** Makes it soft in one direction. */
    static void soften(KernelContext gpu, FloatArray from, FloatArray view, FloatArray to, int right, int down) {
        int id = gpu.globalIdx;
        int wide = (int) view.get(WIDTH) / SMALL;
        int high = (int) view.get(HEIGHT) / SMALL;
        if (id < wide * high) {
            int y = id / wide;
            int x = id - y * wide;
            float sum = 0f;
            float all = 0f;
            for (int n = -14; n <= 14; n++) {
                int i = TornadoMath.max(0, TornadoMath.min(wide - 1, x + n * right));
                int j = TornadoMath.max(0, TornadoMath.min(high - 1, y + n * down));
                float weight = TornadoMath.exp(-n * n * 0.10f) + 0.12f * TornadoMath.exp(-n * n * 0.014f);
                sum += weight * from.get(j * wide + i);
                all += weight;
            }
            to.set(id, sum / all);
        }
    }

    /** One byte for each pixel, four in a number. The page gives it the color. */
    static void develop(KernelContext gpu, FloatArray light, FloatArray small, FloatArray view, IntArray picture) {
        int id = gpu.globalIdx;
        int wide = (int) view.get(WIDTH);
        int high = (int) view.get(HEIGHT);
        if (id < wide * high / 4) {
            int w = wide / SMALL;
            int h = high / SMALL;
            int four = 0;
            for (int n = 0; n < 4; n++) {
                int pixel = id * 4 + n;
                int py = pixel / wide;
                int px = pixel - py * wide;
                float x = TornadoMath.max(0f, TornadoMath.min(w - 1.01f, (px + 0.5f) / SMALL - 0.5f));
                float y = TornadoMath.max(0f, TornadoMath.min(h - 1.01f, (py + 0.5f) / SMALL - 0.5f));
                int i = (int) x;
                int j = (int) y;
                float a = x - i;
                float b = y - j;
                float glow = (small.get(j * w + i) * (1f - a) + small.get(j * w + i + 1) * a) * (1f - b) + (small.get((j + 1) * w + i) * (1f - a) + small.get((j + 1) * w + i + 1) * a) * b;
                float value = light.get(pixel) + glow * view.get(GLOW);
                value = 1f - TornadoMath.exp(-value * 1.5f);
                four = four | ((int) (TornadoMath.min(1f, value) * 255f) << (8 * n));
            }
            picture.set(id, four);
        }
    }
}
