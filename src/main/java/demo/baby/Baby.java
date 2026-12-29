package demo.baby;

/**
 * The Manchester Baby, instruction for instruction: a store of 32 lines with 32 bits, an accumulator, and the number of the current line.
 * An instruction has its line in bits 0 to 4 and its function in bits 13 to 15. All other bits are free.
 */
final class Baby {

    static final int LINES = 32;
    static final int JMP = 0, JRP = 1, LDN = 2, STO = 3, SUB = 4, CMP = 6, STP = 7; // 5 does the same as 4
    static final double SECONDS = 0.0012; // for one instruction

    final int[] store = new int[LINES];
    int accumulator;
    int control; // the line of the last instruction; the first one is in line 1
    boolean stopped;
    long count;

    Baby(int[] program) {
        System.arraycopy(program, 0, store, 0, LINES);
    }

    void step() {
        if (stopped) {
            return;
        }
        control++;
        int now = store[control & 31];
        int line = now & 31;
        int value = store[line];
        switch (now >>> 13 & 7) {
            case JMP -> control = value;
            case JRP -> control += value;
            case LDN -> accumulator = -value;
            case STO -> store[line] = accumulator;
            case CMP -> control += accumulator < 0 ? 1 : 0;
            case STP -> stopped = true;
            default -> accumulator -= value;
        }
        count++;
    }

    Baby run(long most) {
        for (long n = 0; n < most && !stopped; n++) {
            step();
        }
        return this;
    }

    static int code(int function, int line) {
        return function << 13 | line;
    }
}
