package demo.baby;

import static demo.baby.Baby.CMP;
import static demo.baby.Baby.JMP;
import static demo.baby.Baby.JRP;
import static demo.baby.Baby.LDN;
import static demo.baby.Baby.STO;
import static demo.baby.Baby.STP;
import static demo.baby.Baby.SUB;
import static demo.baby.Baby.code;

/** Programs from 1948. */
final class Programs {

    static final int FIRST_LAST = 25; // the last line that the first program needs

    /**
     * The highest factor of a number: the program of 21 June 1948, as Tom Kilburn and Geoff Tootill reconstructed it in 1996.
     * When it stops, line 20 has the answer less one.
     */
    static int[] first(int number) {
        var s = new int[Baby.LINES];
        s[1] = code(LDN, 18); // clear the accumulator
        s[2] = code(LDN, 19); // load the number
        s[3] = code(SUB, 20); // take away the trial factor
        s[4] = code(CMP, 0); // below zero?
        s[5] = code(JRP, 21); // no: once more
        s[6] = code(SUB, 22); // yes: that was one too many
        s[7] = code(STO, 24); // keep the remainder
        s[8] = code(LDN, 22);
        s[9] = code(SUB, 23); // the next trial factor is one less
        s[10] = code(STO, 20);
        s[11] = code(LDN, 20);
        s[12] = code(STO, 22);
        s[13] = code(LDN, 24);
        s[14] = code(CMP, 0); // was there a remainder?
        s[15] = code(JMP, 25); // no: go to the end
        s[16] = code(JMP, 23); // yes: try the next one
        s[17] = code(STP, 0);
        s[19] = -number;
        s[20] = number - 1;
        s[21] = -3;
        s[22] = 1 - number;
        s[23] = 1;
        s[25] = 16;
        return s;
    }

    /** The same task, from Geoff Tootill's notebook, 18 July 1948. When it stops, line 27 has the answer. */
    static int[] amended(int number, int from) {
        var s = new int[Baby.LINES];
        int[] codes = {code(LDN, 24), code(STO, 26), code(LDN, 26), code(STO, 27), code(LDN, 23), code(SUB, 27), code(CMP, 0), code(JRP, 20), code(SUB, 26), code(STO, 25), code(LDN, 25), code(CMP, 0), code(STP, 0), code(LDN, 26), code(SUB, 21), code(STO, 27), code(LDN, 27), code(STO, 26), code(JMP, 22)};
        System.arraycopy(codes, 0, s, 1, codes.length);
        s[20] = -3;
        s[21] = 1;
        s[22] = 4;
        s[23] = -number;
        s[24] = from;
        return s;
    }
}
