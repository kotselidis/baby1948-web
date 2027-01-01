package demo.baby;

import static demo.baby.Baby.LDN;
import static demo.baby.Baby.STO;
import static demo.baby.Baby.STP;
import static demo.baby.Baby.SUB;
import static demo.baby.Baby.code;

/** Two programs for the Baby: one multiplies by a weight, one adds up. The Baby can only subtract. */
final class Sums {

    static final int MOST = 15; // numbers that one Baby can add up
    static final int IN = 0, KEPT = 30, TURNED = 31; // lines of the multiplication: the number, the result, the number with its sign turned

    /** Multiplies line 0 by a weight. The weight is not a number in the store; it is the program. @param weight -127 to 127 */
    static int[] times(int weight) {
        var s = new int[Baby.LINES];
        int at = 1;
        s[at++] = code(LDN, IN);
        s[at++] = code(STO, TURNED);
        if (weight == 0) {
            s[at++] = code(SUB, TURNED);
        } else {
            int[] digits = new int[9]; // each -1, 0 or 1, and never two in a row that are not 0
            int high = 0;
            for (int n = 0, left = weight; left != 0; n++, left >>= 1) {
                if ((left & 1) != 0) {
                    digits[n] = 2 - (left & 3);
                    left -= digits[n];
                    high = n;
                }
            }
            if ((high % 2 == 0 ? digits[high] : -digits[high]) > 0) {
                s[at++] = code(LDN, TURNED);
            }
            for (int n = high - 1; n >= 0; n--) { // twice as much, and the sign turns
                s[at++] = code(STO, KEPT);
                s[at++] = code(LDN, KEPT);
                s[at++] = code(SUB, KEPT);
                int digit = n % 2 == 0 ? digits[n] : -digits[n];
                if (digit != 0) {
                    s[at++] = code(SUB, digit > 0 ? TURNED : IN);
                }
            }
        }
        s[at++] = code(STO, KEPT);
        s[at++] = code(STP, 0);
        if (at > KEPT) {
            throw new IllegalStateException("no room for " + weight);
        }
        return s;
    }

    /** Adds up the numbers in the lines 0, 18, 19, ... and leaves the sum in line 0, with its sign turned. */
    static int[] add(int count) {
        var s = new int[Baby.LINES];
        s[1] = code(LDN, 0);
        for (int n = 1; n < count; n++) {
            s[n + 1] = code(SUB, 17 + n);
        }
        s[count + 1] = code(STO, 0);
        s[count + 2] = code(STP, 0);
        return s;
    }

    /** Reads from a program what it multiplies by: it is the answer for a 1. */
    static int weight(int[] store) {
        var baby = new Baby(store);
        baby.store[IN] = 1;
        return baby.run(100).store[KEPT];
    }

    private Sums() {
    }
}
